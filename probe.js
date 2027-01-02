(async()=>{
 const note=(name,...args)=>fetch('/qa-'+name+'?'+encodeURIComponent(args.join(' '))).catch(()=>{});
 const pause=ms=>new Promise(resolve=>setTimeout(resolve,ms));
 const canvas=document.querySelector('#canvas');
 const check=async(fn)=>{for(let i=0;i<460;i++){if(fn())return;await pause(1000)}throw Error('Timeout '+document.querySelector('#message')?.textContent?.slice(0,90))};
 try{
   await note('device',navigator.userAgent,innerWidth,innerHeight,devicePixelRatio);
   window.addEventListener('error',e=>note('script',e.message));
   window.addEventListener('unhandledrejection',e=>note('async',e.reason?.message));
   canvas.addEventListener('webglcontextlost',async()=>{
     await pause(800);
     const panel=document.querySelector('#graphics-warning');
     await note('loss',canvas.width,canvas.height,'recovery visible',panel && !panel.hidden);
     await note('FAIL','WebGL context lost');
   },true);
   window.alert=msg=>note('FAIL',msg);
   for(const fn of ['onPrintError','onPrint']){
     const out=config[fn]; config[fn]=(...args)=>{if(/WebGL|ERROR|OpenGL|Godot Engine/i.test(args.join(' ')))note('log',args.join(' ').slice(0,150));out(...args)};
   }
   document.querySelector('#start').click();
   await check(()=>!document.querySelector('#loading'));
   await note('loaded',window.raceitupAssets.fleet,window.raceitupAssets.tracks);
   await check(()=>window.raceitupAssets.fleet===1&&window.raceitupAssets.tracks===1);
   if(sessionStorage.getItem('reload-test')){
     await pause(8000);
     if(document.querySelector('input.game-input'))throw Error('Driver missing after reload');
     if(canvas.getContext('webgl2')?.isContextLost()!==false)throw Error('Context unavailable after reload');
     await note('PASS','WebGL2, loaded, canvas fit, driver accepted, reload without name prompt');
     return;
   }
   await check(()=>document.querySelector('input.game-input'));
   const field=document.querySelector('input.game-input');
   const box=canvas.getBoundingClientRect();
   await note('canvas',box.x,box.y,box.width,box.height);
   if(!canvas.getContext('webgl2')||box.width<240||box.height<130||box.left< -1||box.top< -1||box.right>innerWidth+2||box.bottom>innerHeight+2)throw Error('Canvas fit');
   field.value='MobileQA';field.dispatchEvent(new Event('input'));
   field.dispatchEvent(new KeyboardEvent('keydown',{key:'Enter',bubbles:true,cancelable:true}));
   await check(()=>!document.querySelector('input.game-input'));
   await pause(4000);
   if(document.querySelector('#save-warning').hidden===false)throw Error('Storage warning');
   await note('first','Driver accepted without storage warning');
   sessionStorage.setItem('reload-test','1');
   location.reload();
 }catch(e){await note('FAIL',e.message)}
})();
