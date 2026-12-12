import {chromium} from '../tools/npm/lib/node_modules/playwright/index.mjs';
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {fileURLToPath} from 'node:url';
const out=fileURLToPath(new URL('../validation/oath/',import.meta.url));
fs.mkdirSync(out,{recursive:true});
const url=(process.env.OATH_URL||'http://127.0.0.1:8060/Game/')+'?benchmark';
const browser=await chromium.launch({args:['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
async function exercise(mobile) {
 const id=mobile?'tablet':'desktop';
 const width=mobile?1024:1120,height=mobile?640:630;
 const page=await browser.newPage({viewport:{width,height},isMobile:mobile,hasTouch:mobile,deviceScaleFactor:1});
 const errors=[],steps=[],logs=[];
 const start=Date.now();
 let wasm='';
 page.on('response',r=>{if(r.url().endsWith('.wasm')) wasm=r.headers()['content-type']; if(r.status()>=400) errors.push(`${r.status()} ${r.url()}`)});
 page.on('pageerror',e=>errors.push(String(e)));
 page.on('requestfailed',r=>errors.push(`${r.failure()?.errorText} ${r.url()}`));
 page.on('console',m=>{logs.push(m.text()); if(m.type()==='error'||/SCRIPT ERROR|^ERROR:/.test(m.text())) errors.push(m.text())});
 const wait=async(fn,label)=>{
   await page.waitForFunction(fn,null,{timeout:45000,polling:150});
   const state=await page.evaluate(()=>window.oath);
   steps.push({label,ms:Date.now()-start,state});
   console.log(id,label,JSON.stringify(state));
   return state;
 };
 const mode=name=>wait(`window.oath?.mode==='${name}'`,name);
 const snap=async name=>page.screenshot({path:out+id+'-'+name+'.jpg',quality:90,timeout:60000});
 const ratio=width/1280;
 const tap=(x,y)=>page.touchscreen.tap(x*ratio,y*ratio);
 const key=k=>page.keyboard.press(k,{delay:100});
 try{
   await page.goto(url,{waitUntil:'domcontentloaded'});
   await mode('main');
   await page.waitForSelector('#veil',{state:'detached'});
   await snap('main');
   assert.equal(wasm,'application/wasm');
   if(mobile){
     await tap(338,541);
     await mode('settings');
     await tap(640,508);
     await wait('oath.scale>1','resize');
     await tap(640,606);
     await mode('layout');
     const client=await page.context().newCDPSession(page);
     const touch=(type,coords)=>client.send('Input.dispatchTouchEvent',{type,touchPoints:coords.map(([x,y],id)=>({x:x*ratio,y:y*ratio,id}))});
     await touch('touchStart',[[1134,646]]);
     await touch('touchMove',[[1144,691]]);
     await touch('touchEnd',[]);
     await wait('oath.layout===1','drag');
     await snap('layout');
     await tap(1092,62);
     await mode('settings');
     await tap(640,672);
     await mode('main');
     await tap(338,486);
     await mode('dialogue');
     await tap(640,540);
     await wait('oath.line===1','next');
     await tap(1186,39);
     await mode('play');
     await wait('oath.fps>0 && oath.z===41','standing');
     await snap('play');
     await touch('touchStart',[[190,580],[665,410]]);
     await touch('touchMove',[[189,495],[752,415]]);
     await wait('oath.z<40.95 && Math.abs(oath.yaw)>.08','simultaneous movement + look');
     await touch('touchStart',[[189,495],[752,415],[1144,691]]);
     await wait("oath.action.length>0",'third-finger attack');
     await touch('touchEnd',[]);
     await tap(1021,55);
     await mode('pause');
     await page.reload({waitUntil:'domcontentloaded'});
     await wait("window.oath?.mode==='main' && oath.layout===1 && oath.scale>1",'prefs reload');
     await tap(338,486);
     await mode('play');
   }else{
     await key('Enter');
     await mode('dialogue');
     await key('Enter');
     await wait('oath.line===1','next');
     await key('Escape');
     await mode('play');
     await key('Space');
     await wait('oath.y>7.12 && oath.anim==="jump"','jump');
     await wait('oath.y===7 && oath.anim==="idle"','land');
     await snap('play');
     await page.keyboard.down('w');
     await wait('oath.z<40.4','move');
     await page.keyboard.up('w');
     await key('i');
     await mode('inventory');
     await key('Escape');
     await mode('play');
     await key('m');
     await mode('map');
     await snap('map');
     await key('Escape');
     await mode('play');
     await key('p');
     await mode('pause');
   }
   assert.deepEqual(errors,[]);
 }catch(e){console.error(id,e,logs.slice(-20),await page.evaluate(()=>window.oath).catch(()=>null)); await snap('failure').catch(()=>{});process.exitCode=1;errors.push(String(e))}
 finally{
   fs.writeFileSync(out+id+'.json',JSON.stringify({id,width,height,wasm,steps,errors,logs:logs.slice(-60)},null,2));
   await page.close();
 }
}
try{
 if(!process.argv.includes('--tablet')) await exercise(false);
 if(!process.argv.includes('--desktop')) await exercise(true);
}finally{await browser.close()}
