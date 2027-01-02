const {firefox,webkit,chromium}=require('playwright');
const engine=process.env.ENGINE;
const assert=require('node:assert/strict');
(async()=>{
 const browser=await ({firefox,webkit,chromium}[engine]).launch({headless:false,...(engine==='chromium'?{args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']} :{}),...(engine==='firefox'?{firefoxUserPrefs:{'webgl.force-enabled':true,'webgl.disabled':false}}:{})});
 try{
  const device=process.env.DEVICE;
  const sizes=device==='phone'?[[844,390]]:device==='tablet'?[[820,1180]]:[[390,844],[844,390],[360,740],[740,360],[820,1180],[1180,820],[844,390]];
  const [w,h]=sizes[0];
  const page=await browser.newPage({viewport:{width:w,height:h},hasTouch:true,deviceScaleFactor:device==='phone'?2:1,isMobile:device!=='rotation'});
  page.on('pageerror',e=>console.log('PAGEERROR',e.message));
  page.on('requestfailed',req=>console.log('REQUEST FAILED',req.url().split('?')[0],req.failure()));
  page.on('console',m=>{if(m.type()==='error')console.log('ERROR',m.text().slice(0,200))});
  page.setDefaultTimeout(80000);
  const errors=[];
  page.on('console',m=>{console.log(m.text().slice(0,1200));if(/SCRIPT ERROR|SHADER ERROR|RuntimeError/.test(m.text()))errors.push(m.text())});
  page.on('pageerror',e=>errors.push(String(e)));
  page.context().on('request',req=>{
   if(/^https?:/.test(req.url())&&(!req.url().startsWith('http://127.0.0.1:8777/')||req.method()!=='GET'||req.url().includes('Test110')))errors.push('Unexpected network request');
  });
  page.context().on('response',r=>{if(r.status()>=400)errors.push('HTTP '+r.status()+' '+new URL(r.url()).pathname)});
  await page.addInitScript(()=>window.addEventListener('DOMContentLoaded',()=>{
   console.log('environment',navigator.userAgent,innerWidth,innerHeight,devicePixelRatio);
   const oldStart=Engine.prototype.start;
   if(oldStart)Engine.prototype.start=async function(...args){try{return await oldStart.apply(this,args)}catch(e){console.log('stack',e.stack);throw e}};
  }));
  await page.goto('http://127.0.0.1:8777/run/');
  console.log('WebGL2 available',await page.evaluate(()=>!!document.createElement('canvas').getContext('webgl2')));
  await page.locator('#start').click();
  await page.locator('#loading').waitFor({state:'detached',timeout:220000}).catch(async e=>{console.log('Load failure',await page.locator('#message').textContent());await page.screenshot({path:'shots/load-error.png'});throw e});
  await page.waitForFunction(()=>window.raceitupAssets.fleet===1&&window.raceitupAssets.tracks===1,null,{timeout:120000});
  console.log('WebKit started',device);
  const name=page.locator('input.game-input');
  await name.waitFor({state:'attached',timeout:60000});
  for (const [width,height] of sizes){
    if(device==='rotation')await page.setViewportSize({width,height});
    for(let retry=0;retry<12;retry++){
      await page.waitForTimeout(700);
      const v=await page.evaluate(()=>({inner:[innerWidth,innerHeight],visual:[visualViewport.width,visualViewport.height,visualViewport.scale],screen:[screen.width,screen.height],stage:document.querySelector('#stage').getBoundingClientRect().toJSON(),orientation:matchMedia('(orientation: landscape)').matches}));
      console.log('Viewport requested',width,height,JSON.stringify(v));
      if(Math.abs(v.visual[0]-width)<2&&Math.abs(v.visual[1]-height)<2&&Math.abs(v.stage.width-width)<2)break;
    }
    await page.waitForTimeout(550);
    const box=await page.locator('#canvas').boundingBox();
    console.log(width,height,box);
    const inputBox=await name.boundingBox();
    assert.ok(inputBox.width>50&&inputBox.x>=box.x-1&&inputBox.y>=box.y-1&&inputBox.x+inputBox.width<=box.x+box.width+1&&inputBox.y+inputBox.height<=box.y+box.height+1);
    assert.ok(Math.abs(box.width/box.height-16/9)<.02);

    assert.ok(box.width>300&&box.height>165&&box.x>=-1&&box.y>=-1&&box.x+box.width<=width+2&&box.y+box.height<=height+2);
  }
  assert.equal(await name.getAttribute('autocomplete'),'off');
  assert.equal(await name.getAttribute('autocorrect'),'off');
  await name.tap();await name.fill('Test110'); await name.press('Enter');
  await name.waitFor({state:'detached',timeout:30000});
  await page.waitForTimeout(6500);
  await page.screenshot({path:'shots/home.png'});
  const tap=async(x,y)=>{
    const b=await page.locator('#canvas').boundingBox();
    await page.touchscreen.tap(b.x+x*b.width/1280,b.y+y*b.height/720);
    await page.waitForTimeout(3200);
  };
  await tap(630,612);await tap(220,520);await tap(630,616);
  await page.waitForTimeout(60000);await page.keyboard.down('w');await page.waitForTimeout(4500);await page.keyboard.press('v');await page.keyboard.up('w');
  await page.screenshot({path:'shots/drive.png'});
  assert.ok(await page.evaluate(()=>!!document.getElementById('canvas').getContext('webgl2')));
  if(engine==='chromium'){
    const cdp=await page.context().newCDPSession(page);
    const b=await page.locator('#canvas').boundingBox();
    const point=(id,x,y)=>({id,x:b.x+x*b.width/1280,y:b.y+y*b.height/720});
    await cdp.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[point(1,1170,600),point(2,230,614)]});
    await page.waitForTimeout(2000);
    await page.setViewportSize({width:390,height:844});
    await cdp.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
    await page.waitForTimeout(2000);
    await page.setViewportSize({width:844,height:390});
    await page.waitForTimeout(2200);
    await page.screenshot({path:'shots/rotate.png'});
  }
  await page.evaluate(()=>{window.dispatchEvent(new Event('pagehide'));window.dispatchEvent(new Event('pageshow'))});
  await page.waitForTimeout(2500);
  await page.screenshot({path:'shots/pause.png'});
  await tap(634,187);
  await page.screenshot({path:'shots/resume.png'});
  assert.equal(await page.locator('#save-warning').isVisible(),false);

  assert.deepEqual(errors,[]);
  await page.reload();await page.locator('#start').click();
  await page.locator('#loading').waitFor({state:'detached',timeout:220000}).catch(async e=>{console.log('Load failure',await page.locator('#message').textContent());await page.screenshot({path:'shots/load-error.png'});throw e});
  await page.waitForTimeout(7000);
  await page.waitForFunction(()=>window.raceitupAssets.fleet===1&&window.raceitupAssets.tracks===1,null,{timeout:120000});
  assert.equal(await name.count(),0);
  if(engine==='chromium'){
    const driver=await page.evaluate(async()=>{
      const open=await indexedDB.databases();
      for(const {name} of open){
        const db=await new Promise((res,rej)=>{const req=indexedDB.open(name);req.onsuccess=()=>res(req.result);req.onerror=()=>rej(req.error)});
        try{
          if(!db.objectStoreNames.contains('FILE_DATA'))continue;
          const rows=await new Promise((res,rej)=>{const r=db.transaction('FILE_DATA').objectStore('FILE_DATA').getAll(); r.onsuccess=()=>res(r.result);r.onerror=()=>rej(r.error)});
          for(const r of rows){if(!r.contents)continue;try{let p=JSON.parse(new TextDecoder().decode(r.contents));if(p.player==='Test110'&&p.options.view===1)return true}catch{}}
        }finally{db.close()}
      }
      return false;
    });
    assert.ok(driver,'camera change must have reached the game and persisted');
  }
  assert.deepEqual(errors,[]);
  if(engine==='chromium'){
    await page.evaluate(()=>document.querySelector('#canvas').getContext('webgl2').getExtension('WEBGL_lose_context').loseContext());
    await page.locator('#graphics-warning').waitFor({state:'visible'});
    await page.locator('#graphics-warning button').click();
    await page.locator('#start').click();
    await page.locator('#loading').waitFor({state:'detached',timeout:160000});
    await page.waitForFunction(()=>window.raceitupAssets.fleet===1&&window.raceitupAssets.tracks===1,null,{timeout:120000});
    await page.waitForTimeout(7500);
    assert.equal(await name.count(),0);
    assert.equal(await page.locator('#graphics-warning').isVisible(),false);
    assert.deepEqual(errors,[]);
    console.log('PASS explicit WebGL loss, reload and saved driver');
  }
  console.log('PASS',engine,'launch, portrait/landscape sizing, driver entry, reload and network check');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
