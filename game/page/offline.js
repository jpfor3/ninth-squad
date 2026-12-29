// Offline play. Every file has its content hash in its address, so files of two versions never mix and an unchanged one is never loaded again.
// The page stores what it downloads anyway; when all files are there it stores itself, and only then the files of older versions go. See page/sw.js.
const FILES=$FILES,BUILD='$BUILD';
window.NSO=(()=>{
const BIG=['index.wasm','index.pck','index.more.pck'],HOME=new URL('./',location.href).href,PAGE=HOME+'index.html',net=window.fetch.bind(window),jobs=[];
const at=n=>HOME+n+'?v='+FILES[n][0];
let room=Promise.resolve(null),able=false,used=false,asked=false,bad=false,fresh=false,looked=0;
const name='ninth-squad '+new URL(HOME).pathname;
try{if(window.isSecureContext&&window.caches&&crypto.subtle&&/^http/.test(location.protocol)){able=true;room=caches.open(name).catch(()=>null)}}catch(e){}
const hash=async b=>[...new Uint8Array(await crypto.subtle.digest('SHA-256',b))].slice(0,8).map(x=>x.toString(16).padStart(2,'0')).join('');
const right=async(n,b)=>b.byteLength===FILES[n][1]&&await hash(b)===FILES[n][0];
const type=n=>n.endsWith('.wasm')?'application/wasm':n.endsWith('.js')?'text/javascript':n.endsWith('.ttf')?'font/ttf':n.endsWith('.png')?'image/png':n.endsWith('manifest')?'application/manifest+json':'application/octet-stream';
const put=async(n,b)=>{const c=await room;if(!c)throw 0;await c.put(at(n),new Response(b,{headers:{'content-type':type(n)}}))};
const once=()=>{try{if(sessionStorage.nsAgain===BUILD)return false;sessionStorage.nsAgain=BUILD;return true}catch(e){return false}};
// one of the big files, from the store or from the network. It passes on what arrives, but holds the last piece until the whole is checked
async function open(n){
 const c=await room;if(!c)return net(at(n));
 let hit=null;try{hit=await c.match(at(n))}catch(e){}
 if(hit){used=true;return hit}
 asked=true;const r=await net(at(n));if(!r.ok||!r.body)return r;
 const all=new Uint8Array(FILES[n][1]),from=r.body.getReader();let size=0,held=null,over=false;
 return new Response(new ReadableStream({async pull(out){for(;;){
  const {done,value}=await from.read();
  if(!done){if(size+value.length>all.length)over=true;else all.set(value,size);size+=value.length;const h=held;held=value;if(h){out.enqueue(h);return}continue}
  if(!over&&size===all.length&&await right(n,all.buffer))jobs.push(put(n,all.buffer).catch(()=>{bad=true}));
  else{ // the server has another version than this page: start again with the new page, but only once
   bad=true;if(n===BIG[2]){look(true);throw new Error('other version')}
   if(once()){location.reload();return new Promise(()=>{})}}
  if(held)out.enqueue(held);out.close();return}
 },cancel(w){return from.cancel(w)}}),{headers:{'content-type':type(n)}});
}
window.fetch=(u,o)=>typeof u==='string'&&BIG.includes(u)?open(u):net(u,o);
try{const A=AudioWorklet.prototype,add=A.addModule;A.addModule=function(u,o){return add.call(this,FILES[u]?at(u):u,o)}}catch(e){}
async function small(n,c){
 if(await c.match(at(n)))return;
 for(const how of ['force-cache','reload']){const r=await net(at(n),{cache:how});if(!r.ok)continue;const b=await r.arrayBuffer();if(await right(n,b))return put(n,b)}
 throw new Error(n);
}
// everything of this version is here: from now on the game starts without a network
async function finish(){
 await Promise.all(jobs);const c=await room;if(!c||bad)return false;
 const mine=new Set([PAGE]);for(const n in FILES)mine.add(at(n));
 const old=await c.match(PAGE);
 if(!old||!(await old.text()).includes("BUILD='"+BUILD+"'")){
  for(const n in FILES)if(BIG.includes(n)){if(!await c.match(at(n)))return false}else await small(n,c);
  const r=await net(HOME,{cache:'no-cache'}),t=r.ok?await r.text():'';
  if(!t.includes("BUILD='"+BUILD+"'")){look(true);return false}
  await c.put(PAGE,new Response(t,{headers:{'content-type':'text/html; charset=utf-8'}}));
 }
 for(const q of await c.keys())if(!mine.has(q.url))await c.delete(q);
 return true;
}
// is there a newer version? The title screen says so, see content/backup.gd
async function look(now){
 if(fresh||!now&&Date.now()-looked<600000)return;looked=Date.now();
 try{const r=await net('build.txt?t='+looked,{cache:'no-store'}),t=r.ok?(await r.text()).trim():'';if(/^[0-9a-f]{16}$/.test(t)&&t!==BUILD)fresh=true}catch(e){}
}
// a script that is only needed now and then (page/link.js): its address, once the right version of it is at hand
async function part(n){const c=await room;if(c)await small(n,c);return at(n)}
return{open,part,finish:()=>finish().then(ok=>{NSO.whole=ok},()=>{}),whole:false,isNew:()=>fresh,
 started(){
  try{sessionStorage.removeItem('nsAgain')}catch(e){}
  if(able)try{navigator.serviceWorker.register('sw.js').catch(()=>{})}catch(e){}
  setTimeout(look,15000);addEventListener('online',()=>look());document.addEventListener('visibilitychange',()=>{if(!document.hidden)look()});
  // ask the browser not to clear the saved game. Firefox would show a question, so there it is only used if already allowed
  (async()=>{try{const s=navigator.storage;if(!s||!s.persist||await s.persisted())return;if(/Firefox/.test(navigator.userAgent)&&(await navigator.permissions.query({name:'persistent-storage'})).state!=='granted')return;await s.persist()}catch(e){}})();
 },
 // the game did not start although all files came from the store: if there is a network, the next try loads them again
 failed(){if(used&&!asked)net('build.txt?t='+Date.now(),{cache:'no-store'}).then(r=>{if(r.ok)return caches.delete(name)}).catch(()=>{})}};
})();
