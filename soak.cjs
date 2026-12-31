const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const {execFileSync}=require('node:child_process');
(async()=>{
 const browser=await chromium.launch({executablePath:execFileSync('which',['google-chrome'],{encoding:'utf8'}).trim(),args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
 const page=await browser.newPage({viewport:{width:1280,height:720},hasTouch:true});
 // Mirror the signal on its way to the real audio output, using an analyser with no outgoing connection.
 await page.addInitScript(()=>{
  const native=AudioNode.prototype.connect;
  const seen=new WeakSet();
  window.engineProbe={sources:[],windows:{},phase:'load'};
  AudioNode.prototype.connect=function(dest,...args){
    const result=native.call(this,dest,...args);
    if(dest===this.context.destination&&!seen.has(this)){
      seen.add(this);
      const stats=window.engineProbe;
      stats.sources.push(this.constructor.name);
      const meter=this.context.createAnalyser();
      meter.fftSize=4096;
      meter.smoothingTimeConstant=0;
      native.call(this,meter);
      const pcm=new Float32Array(meter.fftSize);
      const freq=new Float32Array(meter.frequencyBinCount);
      setInterval(()=>{
        if(this.context.state!=='running')return;
        meter.getFloatTimeDomainData(pcm);meter.getFloatFrequencyData(freq);
        const data=stats.windows[stats.phase]??={samples:0,audible:0,peak:0,tones:{}};
        data.samples++;
        let energy=0;
        for(const f of pcm){energy+=f*f;data.peak=Math.max(data.peak,Math.abs(f))}
        if(energy/pcm.length>.000001){
          data.audible++;
          const hz=this.context.sampleRate/meter.fftSize;
          const low=freq.slice(2,Math.round(380/hz));
          const tone=Math.round((low.indexOf(Math.max(...low))+2)*hz);
          data.tones[tone]=(data.tones[tone]||0)+1;
        }
      },80);
    }
    return result;
  }
 });
 const errors=[];
 const address=process.env.GAME_URL||'https://raceitup.prateekdubey.in/run/';
 const seenPaths=new Set();
 page.context().on('request', req=>{
   const url=new URL(req.url());
   if(!/^https?:$/.test(url.protocol))return;
   seenPaths.add(url.pathname);
   if (url.origin!==new URL(address).origin||req.method()!=='GET'||req.url().includes('QA104')) errors.push('Unexpected request '+url.origin+url.pathname);
 });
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
     try{const p=JSON.parse(new TextDecoder().decode(row.contents));if(p.player==='QA104')return {view:p.options.view,mirror:p.options.mirror}}catch{}
    }
   }finally{db.close()}
  }
  return null;
 });
 try{
  await page.goto(address);
  await start();
  const field=page.locator('input.game-input');
  await field.waitFor({state:'attached',timeout:60000});
  await field.fill('QA104');await field.press('Enter');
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
  await page.keyboard.press('m');await checkSaved(0,true);await page.evaluate(()=>window.engineProbe.phase='driving');
  const cdp=await page.context().newCDPSession(page);
  await page.evaluate(()=>{
    const gl=document.querySelector('#canvas').getContext('webgl2');
    if(!gl)throw Error('WebGL2 missing');
    window.frameProbe={frames:0,loss:false,ms:[],last:performance.now()};
    gl.canvas.addEventListener('webglcontextlost',()=>{window.frameProbe.loss=true});
    const tick=now=>{const f=window.frameProbe;f.frames++;f.ms.push(now-f.last);f.last=now;requestAnimationFrame(tick)};
    requestAnimationFrame(tick);
  });
  await page.keyboard.down('w');
  const started=Date.now();let view=0,prev=started;
  const memory=[];
  for(let minute=1;minute<=60;minute++){
    await wait(Math.max(0,started+minute*60000-Date.now()));
    const stats=await page.evaluate(()=>{
      const f=window.frameProbe,a=f.ms.splice(0).sort((x,y)=>x-y);
      const drive=window.engineProbe.windows.driving;
      return {frames:a.length,p95:a[Math.floor(.95*a.length)],loss:f.loss,audio:drive?.audible};
    });
    const heap=await cdp.send('Runtime.getHeapUsage');
    const now=Date.now();
    console.log('minute',minute,'elapsed',(now-started)/1000,'rAF/s',stats.frames*1000/(now-prev),'p95',stats.p95,'audible',stats.audio,'JS MiB',heap.usedSize/1048576,'backing MiB',heap.backingStorageSize/1048576);
    prev=now;
    memory.push(heap.backingStorageSize/1048576);
    assert.ok(!stats.loss&&stats.frames>0&&stats.audio>0);
    assert.deepEqual(errors,[]);
    if(minute%3===0){
      await page.keyboard.press('v');view=(view+1)%5;await checkSaved(view,true);
      if(minute%15===0)await shot('minute-'+minute);
    }
    if(minute%4===0)await page.keyboard.down('a');else await page.keyboard.up('a');
    if(minute%6===0)await page.keyboard.down('Shift');else await page.keyboard.up('Shift');
  }
  await page.keyboard.up('w');await page.keyboard.up('a');await page.keyboard.up('Shift');
  assert.ok(Date.now()-started>=3600*1000);
  console.log('Backing storage after warmup min/max MiB', Math.min(...memory.slice(5)),Math.max(...memory.slice(5)));
  assert.deepEqual(await save(),{view,mirror:true});
  await page.reload();await start();await wait(6000);await checkSaved(view,true);
  assert.equal(await field.count(),0);assert.deepEqual(errors,[]);
  console.log('PASS continuous 60-minute browser drive with persisted view and mirror');
 }catch(e){await shot('failure').catch(()=>{});throw e}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
