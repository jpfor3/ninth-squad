// Offline play for real: node bake/test_offline.mjs [port], after ./build.sh. Starts its own small server (web/ under /ninth-squad/) and Chrome.
// First visit, server gone, half a download, an update, a slow page, a page and a file of two versions, plain http, a sandboxed frame. Pictures land in bake/new/.
import {spawn} from 'node:child_process';import fs from 'node:fs';import http from 'node:http';import crypto from 'node:crypto';
const PORT=+(process.argv[2]||8131),D=import.meta.dirname,WEB=D+'/../web/',OUT=D+'/new/',PROF=OUT+'prof'+process.pid,SUB='/ninth-squad/';
const sl=ms=>new Promise(r=>setTimeout(r,ms)),sha=b=>crypto.createHash('sha256').update(b).digest('hex').slice(0,16);
// a second version: another index.pck, the rest is the same
const one={};for(const n of fs.readdirSync(WEB))if(!n.endsWith('.import'))one[n]=fs.readFileSync(WEB+n);
const B1=one['build.txt'].toString().trim(),B2='0123456789abcdef',two={...one};two['index.pck']=Buffer.concat([one['index.pck'],Buffer.alloc(64)]);
two['index.html']=Buffer.from(one['index.html'].toString().replaceAll(sha(one['index.pck']),sha(two['index.pck'])).replaceAll(''+one['index.pck'].length,''+two['index.pck'].length).replaceAll(B1,B2));two['build.txt']=Buffer.from(B2);
let site=one,log=[],cut='',slow=0,html=null,cors=false,socks=new Set(),srv;
const types={js:'text/javascript',html:'text/html',wasm:'application/wasm',png:'image/png',ttf:'font/ttf',webmanifest:'application/manifest+json'};
async function answer(q,r){const u=new URL(q.url,'http://x');if(u.pathname==='/frame'){r.setHeader('content-type','text/html');return r.end('<iframe sandbox="allow-scripts" style="position:fixed;inset:0;width:100%;height:100%;border:0" src="'+SUB+'"></iframe>')}
 if(!u.pathname.startsWith(SUB)){r.statusCode=404;return r.end()}const n=u.pathname.slice(SUB.length)||'index.html',b=n==='index.html'&&html?html:site[n];if(n==='index.html')html=null;
 if(!b){log.push([n,404]);r.statusCode=404;return r.end()}
 const tag='"'+sha(b)+'"';r.setHeader('etag',tag);r.setHeader('cache-control','max-age=600');r.setHeader('content-type',types[n.split('.').pop()]||'application/octet-stream');if(cors)r.setHeader('access-control-allow-origin','*');
 if(n==='index.html'&&slow)await sl(slow);if(q.headers['if-none-match']===tag){log.push([n,304]);r.statusCode=304;return r.end()}
 r.setHeader('content-length',b.length);log.push([n,200]);if(n===cut){r.write(b.subarray(0,b.length>>1));await sl(500);return r.destroy()}r.end(b)}
const up=()=>new Promise(ok=>{srv=http.createServer((q,r)=>answer(q,r));srv.on('connection',s=>{socks.add(s);s.on('close',()=>socks.delete(s))});srv.listen(PORT,'127.0.0.1',ok)});
const down=()=>new Promise(ok=>{srv.close(ok);for(const s of socks)s.destroy()});
let bad=0;const want=(s,ok,more='')=>{if(!ok)bad++;console.log(ok?'fine  ':'FAILED',s,more)};
await up();const dp=9900+process.pid%90;
const c=spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',['--headless=new','--user-data-dir='+PROF,'--remote-debugging-port='+dp,'--no-first-run','--mute-audio','--use-angle=metal','--ignore-gpu-blocklist','--host-resolver-rules=MAP game.test 127.0.0.1','about:blank'],{stdio:'ignore'});
try{let t;for(let i=0;i<50&&!t;i++){await sl(200);try{t=(await(await fetch(`http://127.0.0.1:${dp}/json`)).json()).find(x=>x.type==='page')}catch{}}
const ws=new WebSocket(t.webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);let id=0;const p={},errs=[];
ws.onmessage=e=>{const m=JSON.parse(e.data);if(m.id)p[m.id]?.(m.result??m.error);else if(m.method==='Runtime.exceptionThrown')errs.push(m.params.exceptionDetails.exception?.description||m.params.exceptionDetails.text)};
const S=(method,params={})=>new Promise(r=>{p[++id]=r;ws.send(JSON.stringify({id,method,params}))});
const js=async x=>(await S('Runtime.evaluate',{expression:x,awaitPromise:true,returnByValue:true})).result?.value;
const shot=async n=>{const r=await S('Page.captureScreenshot',{format:'png'});fs.writeFileSync(OUT+'offline_'+n+'.png',Buffer.from(r.data,'base64'))};
await S('Runtime.enable');await S('Page.enable');await S('Emulation.setDeviceMetricsOverride',{width:844,height:390,deviceScaleFactor:2,mobile:false});
const home=`http://localhost:${PORT}${SUB}`;let steps='';
// loads the page, waits for the game or the error, tells how long it took
const go=async(u=home,until="!document.getElementById('load')||document.getElementById('load').matches('.go,.bad')")=>{errs.length=0;log=[];const a=Date.now();await S('Page.navigate',{url:u});await sl(150);
 for(let i=0;i<300;i++){const v=await js(`(()=>{try{return document.readyState!=='loading'&&!!window.NS&&(${until})}catch(e){return false}})()`);if(v)break;await sl(100)}
 const ms=Date.now()-a;return{ms,bad:await js("!!document.querySelector('#load.bad')"),build:await js('BUILD'),log:()=>log.map(x=>x.join(' ')).join(', ')}};
const until=async(x,n=100)=>{for(let i=0;i<n;i++){if(await js(x))return true;await sl(100)}return false};
const keys="caches.open('ninth-squad "+SUB+"').then(c=>c.keys()).then(k=>k.map(q=>q.url.split('/').pop()))";
let r=await go();want('first visit starts',!r.bad&&r.build===B1,r.ms+' ms');want('everything is stored',await until('NSO.whole'));
const n=log.filter(x=>x[1]===200).map(x=>x[0]);want('nothing is downloaded twice',new Set(n).size===n.length,r.log());want('music file reached the game',await js('nsMore')===1);
let k=await js(keys);want('11 files in the store',k.length===11,k.join(' '));await sl(1500);await shot('1_first');
await down();r=await go();want('server gone: starts',!r.bad&&r.build===B1,r.ms+' ms');want('music file too',await until('nsMore===1'));await sl(1500);await shot('2_no_server');want('no errors',errs.length===0,errs.join(' | ').slice(0,300));
r=await go(home+'index.html');want('also as index.html',!r.bad);r=await go(home+'#wave-3');want('also with a test link',!r.bad);
await S('Network.enable');await S('Network.emulateNetworkConditions',{offline:true,latency:0,downloadThroughput:-1,uploadThroughput:-1});r=await go();want('flight mode: starts',!r.bad&&r.build===B1,r.ms+' ms');await S('Network.emulateNetworkConditions',{offline:false,latency:0,downloadThroughput:-1,uploadThroughput:-1});
site=two;cut='index.pck';await up();r=await go();want('new version, half a download: says so',r.bad&&r.build===B2,r.ms+' ms');await shot('3_half');await sl(500);k=await js(keys);want('nothing half in the store',k.length===11&&!k.some(x=>x.includes(sha(two['index.pck']))));
await down();r=await go();want('then without a server: the old version still starts',!r.bad&&r.build===B1,r.ms+' ms');
cut='';await up();r=await go();want('update arrives at once',!r.bad&&r.build===B2,r.ms+' ms, '+r.log());want('only the changed file is loaded',!log.some(x=>x[0]==='index.wasm'||x[0]==='index.js'));want('update is stored',await until('NSO.whole'));
k=await js(keys);want('old files are gone',k.length===11&&!k.some(x=>x.includes(sha(one['index.pck']))));
slow=9000;r=await go();want('slow page: does not wait for it',!r.bad&&r.ms<6000,r.ms+' ms');slow=0;
site=one;await sl(14000);want('new version is noticed while running',await until('NSO.isNew()',60));await sl(4000);await shot('4_new_version');want('and nothing reloads',await js('BUILD')===B2);
r=await go();want('after a restart it is there',!r.bad&&r.build===B1);await until('NSO.whole');
site=two;html=one['index.html'];await S('Network.clearBrowserCache');await js("caches.delete('ninth-squad "+SUB+"')");r=await go(home,"BUILD==='"+B2+"'&&(!document.getElementById('load')||document.getElementById('load').matches('.go,.bad'))");want('old page with a new file: starts again with the new page',!r.bad&&r.build===B2,r.log());
site=one;await S('Page.navigate',{url:'about:blank'});r=await go(`http://game.test:${PORT}${SUB}`);want('plain http: plays, stores nothing',!r.bad&&await js('isSecureContext')===false,r.ms+' ms '+errs.join(' | '));await sl(1000);want('plain http: quiet',errs.length===0,errs.join(' | '));
cors=true;errs.length=0;await S('Page.navigate',{url:`http://localhost:${PORT}/frame`});await sl(7000);await shot('5_frame');want('sandboxed frame: see offline_5_frame.png',true,errs.join(' | ').slice(0,300));
console.log(bad?bad+' FAILED':'all fine')}finally{c.kill();await sl(500);fs.rmSync(PROF,{recursive:true,force:true,maxRetries:5,retryDelay:300});srv.close();for(const s of socks)s.destroy();process.exit(bad?1:0)}
