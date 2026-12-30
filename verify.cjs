const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const {execFileSync}=require('node:child_process');
(async()=>{
 const browser=await chromium.launch({executablePath:execFileSync('which',['google-chrome'],{encoding:'utf8'}).trim(),args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
 const page=await browser.newPage({viewport:{width:1280,height:720},hasTouch:true});
 // In this disposable test profile, meter each two-second Web Audio loop
 // without altering its output, gain or pitch.
 await page.addInitScript(()=>{
  const native=AudioBufferSourceNode.prototype.start;
  window.engineProbe={loops:0,rates:[],audible:0,peak:0,samples:0};
  AudioBufferSourceNode.prototype.start=function(...args){
    const b=this.buffer;
    if(b&&this.loop&&Math.abs(b.duration-2)<.012){
      const stats=window.engineProbe;
      stats.loops++;
      const meter=this.context.createAnalyser();
      meter.fftSize=2048;
      this.connect(meter);
      const pcm=new Float32Array(meter.fftSize);
      const interval=setInterval(()=>{
        if(this.context.state!=='running')return;
        meter.getFloatTimeDomainData(pcm);
        let energy=0;
        for(const f of pcm){energy+=f*f;stats.peak=Math.max(stats.peak,Math.abs(f))}
        stats.samples++;
        if(energy/pcm.length>.0001){
          stats.audible++;
          stats.rates.push(Number(this.playbackRate.value.toFixed(3)))
        }
      },100);
      this.addEventListener('ended',()=>{clearInterval(interval);meter.disconnect()},{once:true});
    }
    return native.apply(this,args);
  };
 });
 const errors=[];
 page.on('pageerror',e=>{console.error(e);errors.push(String(e))});
 page.on('console',m=>{if(m.type()==='error'||/Godot Engine|OpenGL/.test(m.text()))console.log(m.text().slice(0,190));if(/SCRIPT ERROR|SHADER ERROR|RuntimeError/.test(m.text()))errors.push(m.text())});
 const wait=ms=>page.waitForTimeout(ms);
 const shot=async name=>{await page.screenshot({path:'shots/'+name+'.png',timeout:45000});console.log('Captured',name)};
 const tap=async(x,y)=>{await page.touchscreen.tap(x,y);await wait(1600)};
 const start=async()=>{
   await page.locator('#start').click();
   await page.locator('#loading').waitFor({state:'detached',timeout:125000});
   await page.waitForFunction(()=>window.raceitupAssets.fleet===1&&window.raceitupAssets.tracks===1,null,{timeout:120000});
   assert.ok(await page.evaluate(()=>!!navigator.serviceWorker.controller));
 };
 const save=()=>page.evaluate(async()=>{
  for(const {name} of await indexedDB.databases()){
   const db=await new Promise((res,rej)=>{let r=indexedDB.open(name);r.onsuccess=()=>res(r.result);r.onerror=()=>rej(r.error)});
   try{
    if(!db.objectStoreNames.contains('FILE_DATA'))continue;
    const rows=await new Promise((res,rej)=>{let s=db.transaction('FILE_DATA').objectStore('FILE_DATA'),keys=s.getAllKeys(),files=s.getAll();files.onsuccess=()=>res(files.result.filter((r,i)=>String(keys.result[i]).endsWith('/Data/profile.json')));files.onerror=()=>rej(files.error)});
    for(const row of rows){
     if(!row.contents)continue;
     try{const p=JSON.parse(new TextDecoder().decode(row.contents));if(p.player==='QA102')return {view:p.options.view,mirror:p.options.mirror}}catch{}
    }
   }finally{db.close()}
  }
  return null;
 });
 try{
  await page.goto('http://127.0.0.1:8511/run/');
  await start();
  const field=page.locator('input.game-input');
  await field.waitFor({state:'attached',timeout:60000});
  await field.fill('QA102');await field.press('Enter');
  await wait(4500);await shot('home');
  await tap(630,612);await tap(220,520);await shot('choose');
  await tap(630,616);
  await wait(38000);await shot('chase');
  const checkSaved=async(view,mirror)=>{
   for(let i=0;i<28;i++){
    const p=await save();if(p?.view===view&&p.mirror===mirror){console.log('Confirmed primary save',p);return}if(i%7===0)console.log('Pending profile',p);await wait(1000)
   }
   assert.deepEqual(await save(),{view,mirror});
  }
  await page.keyboard.press('m');await checkSaved(0,true);await page.keyboard.down('w');
  for(let i=1;i<=4;i++){await page.keyboard.press('v');await checkSaved(i,true);await shot('camera-'+i)}
  await page.keyboard.up('w');await wait(5000);
  const meter=await page.evaluate(()=>{const s=window.engineProbe;return {...s,rates:[...new Set(s.rates)].sort((a,b)=>a-b)}});
  console.log('Engine Web Audio observations',JSON.stringify({...meter,rates:meter.rates.length,min:meter.rates[0],max:meter.rates.at(-1)}));
  assert.ok(meter.loops>=3&&meter.audible>10&&meter.rates.length>3&&meter.peak>.05&&meter.peak<1.01);
  console.log('Saved',await save());
  assert.deepEqual(await save(),{view:4,mirror:true});
  await page.reload();await start();await wait(5000);
  await shot('reopen');assert.equal(await field.count(),0);await tap(630,612);await tap(220,520);await tap(630,616);await wait(38000);
  await shot('resumed-camera');await page.keyboard.press('v');await checkSaved(0,true);
  assert.deepEqual(await save(),{view:0,mirror:true});assert.deepEqual(errors,[]);
  console.log('PASS WebGL2, touch menus, five views, mirror, profile and service worker reload');
 }catch(e){await shot('failure').catch(()=>{});throw e}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
