const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const {execFileSync}=require('node:child_process');
(async()=>{
 const browser=await chromium.launch({executablePath:execFileSync('which',['google-chrome'],{encoding:'utf8'}).trim(),args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
 const page=await browser.newPage({viewport:{width:1280,height:720},hasTouch:true});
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
     try{const p=JSON.parse(new TextDecoder().decode(row.contents));if(p.player==='QA101')return {view:p.options.view,mirror:p.options.mirror}}catch{}
    }
   }finally{db.close()}
  }
  return null;
 });
 try{
  await page.route('https://prateekdubey.in/pulse.php*',r=>r.fulfill({status:200,body:'',contentType:'application/javascript',headers:{'Access-Control-Allow-Origin':'*'}}));
  await page.goto('http://127.0.0.1:8511/run/');
  await start();
  const field=page.locator('input.game-input');
  await field.waitFor({state:'attached',timeout:60000});
  await field.fill('QA101');await field.press('Enter');
  await wait(4500);await shot('home');
  await tap(630,612);await tap(220,520);await shot('choose');
  await tap(630,616);
  await wait(27000);await shot('chase');
  const checkSaved=async(view,mirror)=>{
   for(let i=0;i<28;i++){
    const p=await save();if(p?.view===view&&p.mirror===mirror){console.log('Confirmed primary save',p);return}if(i%7===0)console.log('Pending profile',p);await wait(1000)
   }
   assert.deepEqual(await save(),{view,mirror});
  }
  await page.keyboard.press('m');await checkSaved(0,true);await page.keyboard.down('w');
  for(let i=1;i<=4;i++){await page.keyboard.press('v');await checkSaved(i,true);await shot('camera-'+i)}
  await page.keyboard.up('w');await wait(5000);
  console.log('Saved',await save());
  assert.deepEqual(await save(),{view:4,mirror:true});
  await page.reload();await start();await wait(5000);
  await shot('reopen');assert.equal(await field.count(),0);await tap(982,60);await field.waitFor({state:'attached',timeout:55000});assert.equal(await field.inputValue(),'QA101');
  assert.deepEqual(await save(),{view:4,mirror:true});assert.deepEqual(errors,[]);
  console.log('PASS WebGL2, touch menus, five views, mirror, profile and service worker reload');
 }catch(e){await shot('failure').catch(()=>{});throw e}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})