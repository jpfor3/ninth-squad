// Service worker of the web game. It keeps nothing itself: page/offline.js stores the files, each under its name and content hash
// (index.pck?v=1a2b), and the page that goes with them. This file only answers when the page is not there yet, and has no version of its own.
const HOME=new URL('./',self.location.href),ROOM='ninth-squad '+HOME.pathname,PAGE=HOME.href+'index.html',WAIT=2500;
addEventListener('install',()=>skipWaiting());
addEventListener('activate',e=>e.waitUntil(clients.claim()));
const kept=async u=>{try{return await (await caches.open(ROOM)).match(u)}catch(e){}};
// the page: always the newest from the network, but a phone without a good connection does not wait for it
async function page(q){
 const old=await kept(PAGE);
 const net=fetch(HOME.href,{cache:'no-cache',credentials:'same-origin'}).then(r=>r.redirected?fetch(q):r);
 if(!old)return net;
 const whole=net.then(async r=>r.type==='opaqueredirect'?r:new Response(await r.blob(),{status:r.status,headers:r.headers})); // the limit counts for all of it
 if(!navigator.onLine){whole.catch(()=>{});return old}
 return Promise.race([whole.then(r=>r.status>=500?old:r,()=>old),new Promise(r=>setTimeout(r,WAIT,old))]);
}
addEventListener('fetch',e=>{
 const q=e.request,u=new URL(q.url);
 if(q.method!=='GET'||u.origin!==HOME.origin||!u.pathname.startsWith(HOME.pathname))return;
 const name=u.pathname.slice(HOME.pathname.length);
 if(q.mode==='navigate'){if(name===''||name==='index.html')e.respondWith(page(q))}
 else if(u.searchParams.has('v'))e.respondWith(kept(q.url).then(r=>r||fetch(q)));
});
