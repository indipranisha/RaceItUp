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
 page.on('pageerror',e=>{console.error(e);errors.push(String(e))});
 page.on('console',m=>{if(m.type()==='error'||/Godot Engine|OpenGL/.test(m.text()))console.log(m.text().slice(0,190));if(/SCRIPT ERROR|SHADER ERROR|RuntimeError/.test(m.text()))errors.push(m.text())});
 try{
   // Use the exact packaged code via a test script in the temporary virtual filesystem.
   await page.route('http://127.0.0.1:8511/run/',async route=>{
     const r=await route.fetch();
     const html=await r.text();
     const start="await engine.start({args: ['--main-pack', 'index.pck', ...config.args]});";
     assert.ok(html.includes(start));
     const gd=require('node:fs').readFileSync('listen.gd','utf8');
     const insert="while(assets.fleet!==1||assets.tracks!==1) await new Promise(r=>setTimeout(r,80));engine.copyToFS('/listen.gd',new TextEncoder().encode("+JSON.stringify(gd)+"));await engine.start({args:['--main-pack','index.pck','--script','/listen.gd']});";
     await route.fulfill({response:r,body:html.replace(start,insert)});
   });
   await page.goto('http://127.0.0.1:8511/run/');
   await page.locator('#start').click();
   await page.waitForFunction(()=>window.engineProbe.done,null,{timeout:140000});
   const data=await page.evaluate(()=>window.engineProbe);
   console.log(JSON.stringify(data));
   const tones=key=>Object.entries(data.windows[key].tones).sort((a,b)=>b[1]-a[1])[0][0];
   let changes=0;
   for(let i=0;i<9;i++){
     const keys=[1550,3700].map(rpm=>'car_'+i+'_'+rpm);
     const [a,b]=keys.map(tones);
     console.log('Vehicle',i,'dominant Hz',a,b);
     if(a!==b) changes++;
     for(const key of keys){
       const w=data.windows[key];
       assert.ok(w.audible>=3&&w.peak>.003&&w.peak<1,key);
     }
   }
   assert.ok(changes>=7&&data.windows.quiet.peak<.002);assert.deepEqual(errors,[]);
   console.log('PASS nine engines measured at the Chrome audio output with music off');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
