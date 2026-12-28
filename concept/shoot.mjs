// Usage: node shoot.mjs <url> <outPrefix> <w> <h> <scale> [step ...]
// touch: touchmode: | tp:id,x,y (press) | tm:id,x,y (move) | tu:id (lift)
// step: wait:ms | shot:name | click:x,y | key:Name,ms | eval:file.js | clear: (transparent) | drag:x1,y1,x2,y2,ms
import {spawn} from 'node:child_process';import fs from 'node:fs';
const [,,url,out,w,h,s,...steps]=process.argv;const dir=import.meta.dirname;
const port=9400+Math.floor(Math.random()*400);
const c=spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',['--headless=new',`--user-data-dir=${dir}/.chrome/${process.pid}`,`--remote-debugging-port=${port}`,'--no-first-run','--mute-audio','--use-angle=metal','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--allow-file-access-from-files','about:blank'],{stdio:'ignore'});
const sl=ms=>new Promise(r=>setTimeout(r,ms));
try{let t;for(let i=0;i<50&&!t;i++){await sl(200);try{t=(await(await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x=>x.type==='page')}catch{}}
const ws=new WebSocket(t.webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);let id=0;const p={};
ws.onmessage=e=>{const m=JSON.parse(e.data);if(m.id)p[m.id]?.(m.result??m.error);else if(m.method==='Runtime.exceptionThrown')console.log('ERR',m.params.exceptionDetails.text)};
const S=(method,params={})=>new Promise(r=>{p[++id]=r;ws.send(JSON.stringify({id,method,params}))});
await S('Runtime.enable');await S('Emulation.setDeviceMetricsOverride',{width:+w,height:+h,deviceScaleFactor:+s,mobile:false});await S('Page.navigate',{url});
const tt={};const T=async(type,pts)=>{await S('Input.dispatchTouchEvent',{type,touchPoints:pts})};
const M=(type,x,y)=>S('Input.dispatchMouseEvent',{type,x:+x,y:+y,button:'left',buttons:type==='mouseReleased'?0:1,clickCount:1});
for(const st of steps){const [k,v]=st.split(/:(.*)/);const a=v.split(',');
if(k==='eval'){const r=await S('Runtime.evaluate',{expression:fs.readFileSync(v,'utf8'),awaitPromise:true,returnByValue:true});console.log(JSON.stringify(r.result?.value??r))}
if(k==='touchmode')await S('Emulation.setTouchEmulationEnabled',{enabled:true,maxTouchPoints:5});
if(k==='tp'||k==='tm'){tt[a[0]]={id:+a[0],x:+a[1],y:+a[2]};await T(k==='tp'?'touchStart':'touchMove',Object.values(tt))}
if(k==='tu'){delete tt[a[0]];await T('touchEnd',Object.values(tt))}
if(k==='safe')await S('Emulation.setSafeAreaInsetsOverride',{insets:{left:+a[0],right:+a[1],bottom:+a[2]}});
if(k==='iphone'){await S('Emulation.setUserAgentOverride',{userAgent:'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 Version/18.0 Mobile/15E148 Safari/604.1'});await S('Page.reload')}
if(k==='wait')await sl(+v);
if(k==='clear')await S('Emulation.setDefaultBackgroundColorOverride',{color:{r:0,g:0,b:0,a:0}});
if(k==='shot'){const r=await S('Page.captureScreenshot',{format:'png'});fs.writeFileSync(`${out}${v}.png`,Buffer.from(r.data,'base64'));console.log('shot',v)}
if(k==='click'){await M('mousePressed',...a);await sl(80);await M('mouseReleased',...a)}
if(k==='key'){const vk={ArrowUp:38,ArrowDown:40,ArrowLeft:37,ArrowRight:39,Enter:13,Space:32}[a[0]]??a[0].toUpperCase().charCodeAt(0);const o={key:a[0]==='Space'?' ':a[0],code:a[0].length===1?'Key'+a[0].toUpperCase():a[0],windowsVirtualKeyCode:vk};await S('Input.dispatchKeyEvent',{type:'keyDown',...o});await sl(+a[1]||80);await S('Input.dispatchKeyEvent',{type:'keyUp',...o})}
if(k==='drag'){await M('mousePressed',a[0],a[1]);await sl(60);await M('mouseMoved',a[2],a[3]);await sl(+a[4]);await M('mouseReleased',a[2],a[3])}}
}finally{c.kill();await sl(400);fs.rmSync(`${dir}/.chrome/${process.pid}`,{recursive:true,force:true,maxRetries:5,retryDelay:200})}
