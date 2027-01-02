const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const {execFileSync}=require('node:child_process');
(async()=>{
 const browser=await chromium.launch({executablePath:execFileSync('which',['google-chrome'],{encoding:'utf8'}).trim()});
 const origin='https://raceitup.prateekdubey.in';
 try{
  const ctx=await browser.newContext({viewport:{width:390,height:844}});
  const page=await ctx.newPage(),bad=[],paths=new Set();
  ctx.on('request',req=>{
    const url=new URL(req.url());
    if(!/^https?:$/.test(url.protocol))return;
    paths.add(url.pathname);
    if(url.origin!==origin||req.method()!=='GET'||/local-canary|qa-private|pulse\.php/i.test(req.url())||req.postData())bad.push([req.method(),url.origin,url.pathname]);
  });
  await page.goto(origin+'/?privacy=0.11.0-final',{waitUntil:'networkidle'});
  assert.equal(await page.evaluate(()=>document.querySelector('[name=referrer]')?.content),'no-referrer');
  assert.deepEqual(await page.evaluate(()=>[...document.scripts].map(s=>s.getAttribute('src'))),['views.js',null]);
  assert.equal(await page.locator('script#raceitup-pageviews').count(),1);
  await page.addInitScript(()=>{Object.defineProperty(window,'ResizeObserver',{value:undefined,configurable:true})});
  await page.goto(origin+'/run/?privacy=0.11.0-final');
  const fp=await page.evaluate(()=>{
    const widget=window.raceitupKeyboard.add(0,0,.5,.1,'QA-private','Driver',18,()=>{});
    const input=document.querySelector('input.game-input');
    const result=[input.autocomplete,input.spellcheck,input.getAttribute('autocorrect'),input.value];
    widget.remove();
    result.push(document.querySelectorAll('input.game-input').length);
    return result;
  });
  assert.deepEqual(fp,['off',false,'off','QA-private',0]);
  const open=async()=>{
   const chooser=page.waitForEvent('filechooser',{timeout:10000});
   await page.evaluate(()=>{window.report=null;window.raceitupUpload.open(name=>window.report=[name,window.raceitupUpload.bytes?.length||0],1)});
   return await chooser;
  };
  const image=Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=','base64');
  const result=async()=>{
   await page.waitForFunction(()=>window.report!==null,null,{timeout:10000});
   return await page.evaluate(()=>[...window.report,window.raceitupUpload.bytes,document.querySelectorAll('input[type=file]').length]);
  };
  await (await open()).setFiles({name:'local-canary.PNG',mimeType:'image/png',buffer:image});
  assert.deepEqual(await result(),['picture.png',image.length,null,0]);
  await open();
  await page.evaluate(()=>document.querySelector('input[type=file]').dispatchEvent(new Event('cancel')));
  assert.deepEqual(await result(),['',0,null,0]);
  await (await open()).setFiles({name:'local-canary.jpeg',mimeType:'image/jpeg',buffer:Buffer.alloc(1048577)});
  assert.deepEqual(await result(),['',0,null,0]);
  await page.waitForTimeout(1500);
  assert.deepEqual(bad,[]);
  console.log('PASS name input without ResizeObserver, filename privacy, byte cleanup on selection, cancellation and oversize file, only same-origin GETs across',paths.size,'paths');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
