const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const {execFileSync}=require('node:child_process');
(async()=>{
 const browser=await chromium.launch({executablePath:execFileSync('which',['google-chrome'],{encoding:'utf8'}).trim(),args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
 const page=await browser.newPage({viewport:{width:1280,height:720},hasTouch:true});

 const address='http://127.0.0.1:8777/run/';
 const fs=require('node:fs');
 let current=false;
 const errors=[];
 await page.context().route('**/*',async route=>{
   let req=route.request();
   if(/^https?:/.test(req.url())&&(!req.url().startsWith('http://127.0.0.1:8777/')||req.method()!=='GET'||req.url().includes('QA103'))){
     if(current)errors.push('unexpected '+new URL(req.url()).origin);
     return route.abort();
   }
   await route.continue();
 });
 page.on('pageerror',e=>errors.push(String(e)));
 page.on('console',m=>{if(/SCRIPT ERROR|SHADER ERROR|RuntimeError/.test(m.text()))errors.push(m.text())});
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
     try{const p=JSON.parse(new TextDecoder().decode(row.contents));if(p.player==='QA103')return {view:p.options.view,mirror:p.options.mirror}}catch{}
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
  await field.fill('QA103');await field.press('Enter');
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
  await page.keyboard.press('m');await checkSaved(0,true);
  const packHash=async hash=>{
    await page.waitForFunction(async expected=>{
      const keys=await caches.keys();
      for (const k of keys){
       const list=await (await caches.open(k)).keys();
       if(list.some(item=>item.url.endsWith('/index.pck?v='+expected)))return true;
      }
      return false;
    },hash,{timeout:60000});
    console.log("Verified active pack in CacheStorage",hash);
  };
  await packHash('db57dfbe681f531fec9a6c6c2fbe62e1520b29b68bffdf961270cadb779fa758');
  await page.keyboard.press('v');await checkSaved(1,true);
  await page.keyboard.press('v');await checkSaved(2,true);
  fs.symlinkSync('../release/run','site/updated');fs.renameSync('site/updated','site/run');
  current=true;
  await page.reload();await start();await wait(5600);
  assert.equal(await field.count(),0);await checkSaved(2,true);
  await packHash('5c8e1f8f893ef28ea9c6fa4576faa43d059820939dd4212b0be99abf1a594441');
  await tap(630,612);await tap(220,520);await tap(630,616);await wait(38000);
  await page.keyboard.down('w');await wait(4500);await page.keyboard.up('w');
  await page.keyboard.press('v');await checkSaved(3,true);
  await shot('upgraded');
  assert.deepEqual(errors,[]);
  console.log('PASS 0.10.4 to 0.10.5 through an installed service worker, with the same profile, mirror and view in real Chrome');
 }catch(e){await shot('failure').catch(()=>{});throw e}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
