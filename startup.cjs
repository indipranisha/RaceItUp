const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const {execFileSync}=require('node:child_process');
(async()=>{
 const browser=await chromium.launch({executablePath:execFileSync('which',['google-chrome'],{encoding:'utf8'}).trim(),args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--disable-dev-shm-usage']});
 const page=await browser.newPage({viewport:{width:1280,height:720},hasTouch:true});
 const session=await page.context().newCDPSession(page);
 await session.send('Network.enable');await session.send('Log.enable');
 const failed=new Set();
 session.on('Network.responseReceived',({response:r})=>{console.log('Response',r.status,r.url.slice(0,135));if(r.status>=400)failed.add(r.url)});
 session.on('Log.entryAdded',({entry:e})=>{if(e.level==='error'){console.log('Browser log',e.url||'-',e.text.slice(0,110));if(e.url)failed.add(e.url)}});
 page.on('console',m=>{if(m.type()==='error')console.log('Console',m.location(),m.text().slice(0,110))});
 page.context().on('response',r=>{if(r.status()>=400)failed.add(r.url())});
 try{
  await page.goto("https://raceitup.prateekdubey.in/run/");
  await page.locator('#start').click();
  await page.locator('#loading').waitFor({state:'detached',timeout:125000});
  await page.waitForFunction(()=>window.raceitupAssets.fleet===1&&window.raceitupAssets.tracks===1,null,{timeout:120000});
  await page.waitForTimeout(5000);
  console.log('HTTP errors',Array.from(failed));assert.equal(failed.size,0);
  console.log('PASS startup files and response codes');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});