const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const {execFileSync}=require('node:child_process');
(async()=>{
 const browser=await chromium.launch({executablePath:execFileSync('which',['google-chrome'],{encoding:'utf8'}).trim(),args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
 const page=await browser.newPage({viewport:{width:1280,height:720},hasTouch:true});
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
  await page.addInitScript(()=>{
    window.quotaTest=false;
    const original=IDBObjectStore.prototype.put;
    IDBObjectStore.prototype.put=function(entry,key,...args){
      if(window.quotaTest && this.name==='FILE_DATA' && String(key).endsWith('/Data/profile.json')){
        window.quotaFailureSeen=true;
        throw new DOMException('Full during QA','QuotaExceededError');
      }
      return original.call(this,entry,key,...args);
    }
  });
  await page.goto(address);await start();
  const field=page.locator('input.game-input');
  await field.waitFor({state:'attached',timeout:60000});
  const diagnose=()=>page.evaluate(()=>{
    const warning=document.querySelector('#save-warning');
    const state=()=>[warning.hidden,warning.textContent,warning.getBoundingClientRect().height, getComputedStyle(warning).display]
    return [state(),config.onPrintError===engine.config.onPrintError,engine.rtenv.printErr===config.onPrintError,window.observed]
  });
  await page.evaluate(()=>{
    window.observed=[];
    const banner=document.querySelector('#save-warning');
    new MutationObserver(()=>window.observed.push([banner.hidden,banner.textContent])).observe(banner,{attributes:true,childList:true,subtree:true});
  });
  console.log('INITIAL',await diagnose());
  await field.fill('QA104');await field.press('Enter');
  await wait(6000);
  await tap(630,612);await tap(220,520);await tap(630,616);await wait(23000);
  const checkSaved=async(view,mirror)=>{
    for(let i=0;i<35;i++){
       const p=await save();if(p?.view===view&&p.mirror===mirror){console.log('Confirmed primary save',p);return}await wait(1000)
    }
    assert.deepEqual(await save(),{view,mirror});
  };
  await page.keyboard.press('m');await checkSaved(0,true);
  await page.evaluate(()=>{window.quotaTest=true});
  await page.keyboard.press('v');
  const warning=page.locator('#save-warning');
  await page.waitForFunction(()=>window.quotaFailureSeen);
  await wait(2400);
  console.log('DIAGNOSIS',await diagnose());
  if(!(await warning.isVisible())){
   await page.evaluate(()=>config.onPrintError('Failed to save IDB file system: control'));
   console.log('CONTROL',await diagnose());
   throw Error('runtime callback missing');
  }
  assert.ok(await page.evaluate(()=>window.quotaFailureSeen));
  assert.match(await warning.innerText(),/Progress may be unsaved/);
  await shot('warning');
  await page.evaluate(()=>{window.quotaTest=false});
  await warning.locator('button').click();
  await page.keyboard.press('v');await checkSaved(2,true);
  await page.reload();await start();await wait(6000);await checkSaved(2,true);
  assert.equal(await field.count(),0);
  assert.ok(!await warning.isVisible());
  assert.deepEqual(errors,[]);
  console.log('PASS failed profile write shows an alert, retry persists progress across reload');
  const other=await browser.newPage({viewport:{width:844,height:390},isMobile:true,hasTouch:true});
  await other.addInitScript(()=>{
    const orig=IDBFactory.prototype.open;
    IDBFactory.prototype.open=function(name,...args){
       const req=orig.call(this,name,...args);
       if(String(name).startsWith('/'))req.addEventListener('upgradeneeded',()=>req.transaction.abort());
       return req;
    }
  });
  other.on('console',m=>{if(/IndexedDB|Godot Engine|ERROR/.test(m.text()))console.log(m.text().slice(0,190))});
  await other.goto(address);await other.locator('#start').click();
  await other.locator('#loading').waitFor({state:'detached',timeout:125000});
  await other.locator('input.game-input').waitFor({state:'attached',timeout:60000});
  const denied=other.locator('#save-warning');
  await denied.waitFor({state:'visible',timeout:12000});
  assert.match(await denied.innerText(),/only last for this session/);
  await other.screenshot({path:'shots/denied.png'});
  console.log('PASS storage unavailable triggers visible session-only warning and game opens');
 }catch(e){await shot('failure').catch(()=>{});throw e}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
