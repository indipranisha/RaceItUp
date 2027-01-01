const {firefox,webkit}=require('playwright');
const engine=process.env.ENGINE;
const assert=require('node:assert/strict');
(async()=>{
 const browser=await ({firefox,webkit}[engine]).launch({headless:false,...(engine==='firefox'?{firefoxUserPrefs:{'webgl.force-enabled':true,'webgl.disabled':false}}:{})});
 try{
  const page=await browser.newPage({viewport:{width:1024,height:640},hasTouch:true});
  const errors=[];
  page.on('console',m=>{if(/Godot Engine|OpenGL|error/i.test(m.text()))console.log(m.text().slice(0,180));if(/SCRIPT ERROR|SHADER ERROR|RuntimeError/.test(m.text()))errors.push(m.text())});
  page.on('pageerror',e=>errors.push(String(e)));
  page.context().on('request',req=>{
   if(/^https?:/.test(req.url())&&(!req.url().startsWith('https://raceitup.prateekdubey.in/')||req.method()!=='GET'||req.url().includes('Test105')))errors.push('Unexpected network request');
  });
  page.context().on('response',r=>{if(r.status()>=400)errors.push('HTTP '+r.status()+' '+new URL(r.url()).pathname)});
  await page.goto('https://raceitup.prateekdubey.in/run/');
  console.log('WebGL2 available',await page.evaluate(()=>!!document.createElement('canvas').getContext('webgl2')));
  await page.locator('#start').click();
  await page.locator('#loading').waitFor({state:'detached',timeout:140000});
  await page.waitForFunction(()=>window.raceitupAssets.fleet===1&&window.raceitupAssets.tracks===1,null,{timeout:120000});
  const name=page.locator('input.game-input');
  await name.waitFor({state:'attached',timeout:60000});
  for (const [width,height] of [[390,844],[844,390],[1280,720]]){
    await page.setViewportSize({width,height});await page.waitForTimeout(600);
    const box=await page.locator('#canvas').boundingBox();
    console.log(width,height,box);
    assert.ok(box.width>300&&box.height>165&&box.x>=-1&&box.y>=-1&&box.x+box.width<=width+2&&box.y+box.height<=height+2);
  }
  assert.equal(await name.getAttribute('autocomplete'),'off');
  assert.equal(await name.getAttribute('autocorrect'),'off');
  await name.fill('Test105'); await name.press('Enter');
  await name.waitFor({state:'detached',timeout:30000});
  await page.waitForTimeout(6500);
  await page.screenshot({path:'shots/home.png'});
  const tap=async(x,y)=>{await page.mouse.click(x,y);await page.waitForTimeout(2600)};
  await tap(630,612);await tap(220,520);await tap(630,616);
  await page.waitForTimeout(42000);await page.keyboard.down('w');await page.waitForTimeout(4500);await page.keyboard.press('v');await page.keyboard.up('w');
  await page.screenshot({path:'shots/drive.png'});
  assert.deepEqual(errors,[]);
  await page.reload();await page.locator('#start').click();
  await page.locator('#loading').waitFor({state:'detached',timeout:140000});
  await page.waitForTimeout(7000);
  assert.equal(await name.count(),0);
  assert.deepEqual(errors,[]);
  console.log('PASS',engine,'launch, portrait/landscape sizing, driver entry, reload and network check');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
