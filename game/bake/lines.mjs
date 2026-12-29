// Several real Chrome processes that play "Play together": helper for bake/test_lines.mjs. Each has its own profile and its own fake camera.
// The camera is a file: feed(code) writes the picture of a QR code as raw video, look() turns, shrinks, blurs or darkens it.
import {spawn} from 'child_process';import fs from 'fs';import path from 'path';
export const sl=ms=>new Promise(r=>setTimeout(r,ms));const DIR=path.join(import.meta.dirname,'new','lines');fs.mkdirSync(DIR,{recursive:true});
const all=[];let port=9600+Math.floor(Math.random()*200);
// Chrome reads the file again and again but opens it once: the same file, always the same size, is overwritten in place
const VW=1280,VH=720,FRAME=VW*VH*3/2,HEAD=Buffer.from(`YUV4MPEG2 W${VW} H${VH} F10:1 Ip A1:1 C420mpeg2\n`),MARK=Buffer.from('FRAME\n');
export function picture(m,{side=460,turn=0,skew=0,blur=0,dark=1,noise=0,x=VW/2,y=VH/2}={}){
 const Y=new Float32Array(VW*VH).fill(70*dark);if(m){const n=m.length+8,c=Math.cos(turn),s=Math.sin(turn),z=side/n;
  for(let j=0;j<VH;j++)for(let i=0;i<VW;i++){let v=0;for(let q=0;q<4;q++){const px=i+(q&1)*.5-x,py=j+(q>>1)*.5-y,w=1/(1-skew*px/side),u=(px*c+py*s)*w/z+n/2,t=(-px*s+py*c)*w/z+n/2;const a=Math.floor(u)-4,b=Math.floor(t)-4;v+=u<0||t<0||u>=n||t>=n?70:m[b]&&m[b][a]?28:225}Y[j*VW+i]=v/4*dark}}
 for(let k=0;k<blur;k++){const o=Y.slice();for(let j=1;j<VH-1;j++)for(let i=1;i<VW-1;i++){const p=j*VW+i;Y[p]=(o[p]*2+o[p-1]+o[p+1]+o[p-VW]+o[p+VW])/6}}
 const f=Buffer.alloc(FRAME,128);for(let p=0;p<VW*VH;p++)f[p]=Math.max(16,Math.min(235,Y[p]+(noise?(Math.random()-.5)*noise:0)));return f}
export async function chrome(name,{camera=true,allow=true,w=844,h=390,scale=2,touch=false,open=false,url}={}){
 const prof=path.join(DIR,name),cam=prof+'.y4m';fs.rmSync(prof,{recursive:true,force:true});const p=port++;
 const put=f=>{const fd=fs.openSync(cam,fs.existsSync(cam)?'r+':'w');const one=Buffer.concat([MARK,f]);let at=fs.writeSync(fd,HEAD,0,HEAD.length,0);for(let i=0;i<4;i++)at+=fs.writeSync(fd,one,0,one.length,at);fs.closeSync(fd)};put(picture(null));
 const a=['--headless=new','--user-data-dir='+prof,'--remote-debugging-port='+p,'--no-first-run','--mute-audio','--use-angle=metal','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--disable-background-networking','--no-default-browser-check'];
 if(camera)a.push('--use-fake-device-for-media-stream','--use-file-for-fake-video-capture='+cam);if(camera&&allow)a.push('--use-fake-ui-for-media-stream');if(open)a.push('--disable-features=WebRtcHideLocalIpsWithMdns');if(!allow)a.push('--deny-permission-prompts');
 const c=spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',[...a,'about:blank'],{stdio:'ignore'});let t;for(let i=0;i<60&&!t;i++){await sl(200);try{t=(await(await fetch(`http://127.0.0.1:${p}/json`)).json()).find(x=>x.type==='page')}catch{}}
 const ws=new WebSocket(t.webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);let id=0;const wait={},errs=[],asked=[];
 ws.onmessage=e=>{const m=JSON.parse(e.data);if(m.id){wait[m.id]?.(m.result??m.error);delete wait[m.id]}else if(m.method==='Runtime.exceptionThrown')errs.push(m.params.exceptionDetails.exception?.description||m.params.exceptionDetails.text);else if(m.method==='Runtime.consoleAPICalled'&&m.params.type==='error')errs.push(m.params.args.map(x=>x.value||x.description).join(' '));else if(m.method==='Network.requestWillBeSent')asked.push(m.params.request.url)};
 const S=(method,params={})=>new Promise(r=>{wait[++id]=r;ws.send(JSON.stringify({id,method,params}))});await S('Runtime.enable');await S('Page.enable');await S('Network.enable');await S('Emulation.setDeviceMetricsOverride',{width:w,height:h,deviceScaleFactor:scale,mobile:false});if(touch)await S('Emulation.setTouchEmulationEnabled',{enabled:true,maxTouchPoints:5});
 const me={name,S,errs,asked,pid:c.pid,proc:c,cam,put,
  js:async x=>{const r=await S('Runtime.evaluate',{expression:x,awaitPromise:true,returnByValue:true});return r?.exceptionDetails?'ERR '+(r.exceptionDetails.exception?.description||r.exceptionDetails.text):r?.result?.value},
  until:async(x,ms=20000)=>{const t=Date.now();while(Date.now()-t<ms){if(await me.js(x)===true)return Date.now()-t;await sl(100)}return -1},
  tap:async(x,y)=>{if(touch){await S('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[{x,y}]});await sl(80);await S('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]})}else{await S('Input.dispatchMouseEvent',{type:'mousePressed',x,y,button:'left',buttons:1,clickCount:1});await sl(80);await S('Input.dispatchMouseEvent',{type:'mouseReleased',x,y,button:'left',clickCount:1})}await sl(250)},
  shot:async n=>{const r=await S('Page.captureScreenshot',{format:'png'});fs.writeFileSync(path.join(DIR,n+'.png'),Buffer.from(r.data,'base64'))},
  feed:(m,o)=>put(picture(m,o)),view:async()=>JSON.parse(await me.js('window.nsLink?nsLink.look():"[]"')),
  open:async u=>{await S('Page.navigate',{url:u});return me.until("!!window.NS&&(!document.getElementById('load')||document.getElementById('load').matches('.go,.bad'))",60000)},
  close:async()=>{c.kill();await sl(300);fs.rmSync(prof,{recursive:true,force:true,maxRetries:5,retryDelay:200});fs.rmSync(cam,{force:true})}};
 all.push(me);if(url)await me.open(url);return me}
export const closeAll=()=>Promise.all(all.map(x=>x.close()));
