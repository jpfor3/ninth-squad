// The line between the phones of up to four players in one network (content/link.gd), and what meeting up needs of real HTML (content/meet.gd):
// the camera, the QR code, the text fields. Loaded only when somebody opens the page "Play together".
// No server: a host code carries one offer, the guest code that answers it one answer. Both are read by camera or sent as text.
window.nsLink=(()=>{
const MOST=4,VERSION=1,PART=16000,HEAP=8e6,QUIET=5000,TRY=10000,OLD=300;
// ---------------------------------------------------------------- the code: NSH-...- of a host, NSG-...- of a guest; letters and digits only
// inside: version, guest or host, DTLS role, build, number of the offer, ICE name and password, fingerprint, up to 8 addresses, checksum
const ABC='0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ',ICE='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/',LONG=[0,2,4,5,7,8,10,11,13,14];
const hex=b=>Array.from(b,x=>x.toString(16).padStart(2,'0')).join(''),unhex=s=>Uint8Array.from(s.match(/../g)||[],x=>parseInt(x,16));
function crc(b){let c=-1;for(const x of b){c^=x;for(let k=0;k<8;k++)c=c>>>1^(c&1?0xEDB88320:0)}return ~c>>>0}
function letters(b){let s='';for(let i=0;i<b.length;i+=9){const p=b.slice(i,i+9);let v=0n,t='';for(const x of p)v=v<<8n|BigInt(x);for(let k=LONG[p.length];k--;){t=ABC[Number(v%36n)]+t;v/=36n}s+=t}return s}
function bytes(s){const o=[];for(let i=0;i<s.length;i+=14){const p=s.slice(i,i+14),n=LONG.indexOf(p.length);let v=0n;if(n<1)return null;for(const c of p){const k=ABC.indexOf(c);if(k<0)return null;v=v*36n+BigInt(k)}
 if(v>>BigInt(8*n))return null;for(let k=n;k--;)o.push(Number(v>>BigInt(8*k)&255n))}return Uint8Array.from(o)}
// only addresses of a home network: whatever a code says, nothing is ever sent out of it
const near=a=>a[0]===10||a[0]===192&&a[1]===168||a[0]===172&&a[1]>>4===1||a[0]===169&&a[1]===254||a[0]===100&&a[1]>>6===1;
const SIZE=[4,16,16]; // kinds of address: IPv4, a name of the browser (uuid.local), IPv6 (only fc00::/7)
function v6(s){if(!/^[0-9a-f:]+$/i.test(s))return null;const [a,b,c]=s.split('::');if(c!==undefined)return null;const f=t=>t?t.split(':'):[],x=f(a),y=f(b),n=8-x.length-y.length;if(b===undefined?n:n<1)return null;
 const g=[...x,...Array(b===undefined?0:n).fill('0'),...y];return g.every(q=>/^[0-9a-f]{1,4}$/i.test(q))?Uint8Array.from(g.flatMap(q=>{const v=parseInt(q,16);return[v>>8,v&255]})):null}
function address(line){ // of a candidate line of the browser, null if it is of no use here
 const q=line.replace(/^(a=)?candidate:/,'').split(' ');if(q.length<8||q[1]!=='1'||q[2].toLowerCase()!=='udp'||q[7]!=='host')return null;const p=+q[5],h=q[4];if(!(p>0&&p<65536))return null;
 if(/^\d+\.\d+\.\d+\.\d+$/.test(h)){const a=Uint8Array.from(h.split('.'),Number);return near(a)?{t:0,a,p}:null}
 const m=/^([0-9a-f]{8})-([0-9a-f]{4})-([0-9a-f]{4})-([0-9a-f]{4})-([0-9a-f]{12})\.local$/i.exec(h);if(m)return{t:1,a:unhex(m.slice(1).join('')),p};
 const a=v6(h);return a&&a[0]>>1===126?{t:2,a,p}:null}
function best(list){const rank=c=>c.t===0?(c.a[0]===192?0:c.a[0]===172?1:c.a[0]===10?2:5):c.t===1?3:4,left=[4,2,2],seen={};
 return list.slice().sort((a,b)=>rank(a)-rank(b)).filter(c=>{const k=c.t+hex(c.a)+c.p;if(seen[k]||left[c.t]<1)return false;seen[k]=1;left[c.t]--;return true})}
function pack(o,build){const b=[VERSION,(o.guest?1:0)|(o.active?2:0),...unhex(build),o.id>>8,o.id&255,o.ufrag.length,o.pwd.length];let v=0,n=0;
 for(const c of o.ufrag+o.pwd){v=v<<6|ICE.indexOf(c);n+=6;if(n>=8){n-=8;b.push(v>>n&255);v&=(1<<n)-1}}if(n)b.push(v<<8-n&255);
 b.push(...o.fp,o.c.length);for(const c of o.c)b.push(c.t,...c.a,c.p>>8,c.p&255);const k=crc(b);b.push(k>>>24,k>>16&255,k>>8&255,k&255);return(o.guest?'NSG-':'NSH-')+letters(b)+'-'}
// {why} or everything pack() was given. Nothing of the text itself ever leaves this function, only checked numbers and letters
function unpack(text,build){
 const s=String(text).slice(0,4000).toUpperCase().replace(/[^0-9A-Z-]/g,'');if(!s)return{why:'empty'};
 const m=/NS([HG])-([0-9A-Z]+)(-?)/.exec(s);if(!m)return{why:'foreign'};if(!m[3])return{why:'short'};
 const b=bytes(m[2]);if(!b||b.length<12||b.length>400)return{why:'broken'};const e=b.length-4;if(crc(b.subarray(0,e))!==(b[e]<<24|b[e+1]<<16|b[e+2]<<8|b[e+3])>>>0)return{why:'broken'};
 if(b[0]!==VERSION||hex(b.subarray(2,6))!==build)return{why:'version'};
 const o={guest:!!(b[1]&1),active:!!(b[1]&2),id:b[6]<<8|b[7],c:[]},u=b[8],w=b[9];if(b[1]>3||o.guest!==(m[1]==='G')||u<4||u>32||w<22||w>64)return{why:'broken'};
 let i=10,v=0,n=0,t='';while(t.length<u+w){if(n<6){if(i>=e)return{why:'broken'};v=(v&63)<<8|b[i++];n+=8}n-=6;t+=ICE[v>>n&63]}o.ufrag=t.slice(0,u);o.pwd=t.slice(u);
 if(i+33>e)return{why:'broken'};o.fp=b.slice(i,i+32);i+=32;const k=b[i++];if(k<1||k>8)return{why:'broken'};
 for(let q=0;q<k;q++){const t=b[i++],z=SIZE[t];if(!z||i+z+2>e)return{why:'broken'};const a=b.slice(i,i+z),p=b[i+z]<<8|b[i+z+1];i+=z+2;if(!p||t===0&&!near(a)||t===2&&a[0]>>1!==126)return{why:'broken'};o.c.push({t,a,p})}
 return i===e?o:{why:'broken'}}
const host=c=>c.t===0?c.a.join('.'):c.t===1?hex(c.a).replace(/^(.{8})(.{4})(.{4})(.{4})/,'$1-$2-$3-$4-')+'.local':hex(c.a).match(/.{4}/g).join(':');
const lines=o=>o.c.map((c,i)=>`candidate:${i+1} 1 udp ${2130706431-i*256} ${host(c)} ${c.p} typ host`);
const sdp=o=>['v=0','o=- 1 2 IN IP4 127.0.0.1','s=-','t=0 0','a=group:BUNDLE 0','m=application 9 UDP/DTLS/SCTP webrtc-datachannel','c=IN IP4 0.0.0.0','a=ice-ufrag:'+o.ufrag,'a=ice-pwd:'+o.pwd,'a=fingerprint:sha-256 '+hex(o.fp).toUpperCase().match(/../g).join(':'),
 'a=setup:'+(o.guest?o.active?'active':'passive':'actpass'),'a=mid:0','a=sctp-port:5000','a=max-message-size:65536',...lines(o).map(x=>'a='+x),''].join('\r\n');
// ---------------------------------------------------------------- writing a QR code: capital letters, digits and "-", error correction M
const FIX=[0,10,16,26,18,24,16,18,22,22,26,30,22,22,24,24,28,28,26,26,26],SETS=[0,1,1,1,2,2,4,4,4,5,5,5,8,9,9,10,10,11,13,14,16];
function qr(text){const AL='0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:',bit=[],put=(v,n)=>{while(n--)bit.push(v>>n&1)};let ver=0,room=0,all=0;
 for(let v=1;v<=20&&!ver;v++){let r=(16*v+128)*v+64;if(v>1){const n=(v/7|0)+2;r-=(25*n-10)*n-55;if(v>6)r-=36}all=r>>3;room=(all-FIX[v]*SETS[v])*8;if(4+(v<10?9:11)+Math.ceil(text.length*5.5)<=room)ver=v}
 if(!ver)return null;put(2,4);put(text.length,ver<10?9:11);for(let i=0;i<text.length;i+=2){const a=AL.indexOf(text[i]);i+1<text.length?put(a*45+AL.indexOf(text[i+1]),11):put(a,6)}
 put(0,Math.min(4,room-bit.length));while(bit.length%8)bit.push(0);const data=[];for(let i=0;i<bit.length;i+=8)data.push(parseInt(bit.slice(i,i+8).join(''),2));for(let p=236;data.length<room/8;p^=253)data.push(p);
 const mul=(a,b)=>{let z=0;for(let i=7;i>=0;i--)z=z<<1^(z>>7)*285^(b>>i&1)*a;return z},ec=FIX[ver],gen=Array(ec-1).fill(0).concat(1);let root=1;for(let i=0;i<ec;i++){for(let j=0;j<ec;j++){gen[j]=mul(gen[j],root);if(j+1<ec)gen[j]^=gen[j+1]}root=mul(root,2)}
 const sets=SETS[ver],few=sets-all%sets,len=all/sets|0,D=[],E=[];let at=0;for(let i=0;i<sets;i++){const d=data.slice(at,at+=len-ec+(i<few?0:1)),r=Array(ec).fill(0);for(const x of d){const f=x^r.shift();r.push(0);gen.forEach((g,j)=>r[j]^=mul(g,f))}D.push(d);E.push(r)}
 const code=[];for(let i=0;i<=len-ec;i++)for(const d of D)if(i<d.length)code.push(d[i]);for(let i=0;i<ec;i++)for(const r of E)code.push(r[i]);
 const n=ver*4+17,m=Array.from({length:n},()=>new Uint8Array(n)),fix=Array.from({length:n},()=>new Uint8Array(n)),set=(x,y,v)=>{m[y][x]=v?1:0;fix[y][x]=1};
 for(let i=0;i<n;i++){set(6,i,i%2===0);set(i,6,i%2===0)}
 for(const [cx,cy] of [[3,3],[n-4,3],[3,n-4]])for(let y=-4;y<5;y++)for(let x=-4;x<5;x++){const d=Math.max(Math.abs(x),Math.abs(y)),X=cx+x,Y=cy+y;if(X>=0&&X<n&&Y>=0&&Y<n)set(X,Y,d!==2&&d!==4)}
 const pos=[];if(ver>1){const k=(ver/7|0)+2,st=Math.ceil((ver*4+4)/(k*2-2))*2;pos.push(6);for(let p=n-7;pos.length<k;p-=st)pos.splice(1,0,p)}
 const l=pos.length-1;pos.forEach((a,i)=>pos.forEach((b,j)=>{if(!(i===0&&j===0||i===0&&j===l||i===l&&j===0))for(let y=-2;y<3;y++)for(let x=-2;x<3;x++)set(a+x,b+y,Math.max(Math.abs(x),Math.abs(y))!==1)}));
 const form=k=>{let r=k;for(let i=0;i<10;i++)r=r<<1^(r>>9)*1335;const b=(k<<10|r)^21522,g=i=>b>>i&1;for(let i=0;i<6;i++)set(8,i,g(i));set(8,7,g(6));set(8,8,g(7));set(7,8,g(8));for(let i=9;i<15;i++)set(14-i,8,g(i));for(let i=0;i<8;i++)set(n-1-i,8,g(i));for(let i=8;i<15;i++)set(8,n-15+i,g(i));set(8,n-8,1)};
 form(0);if(ver>6){let r=ver;for(let i=0;i<12;i++)r=r<<1^(r>>11)*7973;const b=ver<<12|r;for(let i=0;i<18;i++){const v=b>>i&1,x=n-11+i%3,y=i/3|0;set(x,y,v);set(y,x,v)}}
 let i=0;for(let r=n-1;r>=1;r-=2){if(r===6)r=5;for(let v=0;v<n;v++)for(let j=0;j<2;j++){const x=r-j,y=(r+1&2)===0?n-1-v:v;if(!fix[y][x]&&i<code.length*8){m[y][x]=code[i>>3]>>7-(i&7)&1;i++}}}
 const M=[(x,y)=>(x+y)%2,(x,y)=>y%2,(x,y)=>x%3,(x,y)=>(x+y)%3,(x,y)=>((x/3|0)+(y/2|0))%2,(x,y)=>x*y%2+x*y%3,(x,y)=>(x*y%2+x*y%3)%2,(x,y)=>((x+y)%2+x*y%3)%2];
 const flip=k=>{for(let y=0;y<n;y++)for(let x=0;x<n;x++)if(!fix[y][x]&&M[k](x,y)===0)m[y][x]^=1};
 const cost=()=>{let c=0,dark=0;for(let a=0;a<2;a++)for(let y=0;y<n;y++){let run=0,was=-1,s='';for(let x=0;x<n;x++){const v=a?m[x][y]:m[y][x];s+=v;if(!a)dark+=v;if(v===was){run++;if(run===5)c+=3;else if(run>5)c++}else{was=v;run=1}}for(const p of ['00001011101','10111010000'])for(let k=s.indexOf(p);k>=0;k=s.indexOf(p,k+1))c+=40}
  for(let y=1;y<n;y++)for(let x=1;x<n;x++)if(m[y][x]===m[y-1][x]&&m[y][x]===m[y][x-1]&&m[y][x]===m[y-1][x-1])c+=3;return c+Math.floor(Math.abs(dark/(n*n)*20-10))*10};
 let low=1e9,pick=0;for(let k=0;k<8;k++){flip(k);form(k);const c=cost();if(c<low){low=c;pick=k}flip(k)}flip(pick);form(pick);return m}
// ---------------------------------------------------------------- the lines
const now=()=>performance.now(),build=()=>typeof BUILD==='string'&&/^[0-9a-f]{16}$/.test(BUILD)?BUILD.slice(0,8):'00000000';
const KINDS=['Computer','iPhone','iPad','Android','Mac'],me=(()=>{const a=navigator.userAgent||'';return/iPhone/.test(a)?1:/iPad/.test(a)||/Macintosh/.test(a)&&navigator.maxTouchPoints>1?2:/Android/.test(a)?3:/Macintosh/.test(a)?4:0})();
// first byte of a message: DATA the last part, PART_ a part before it, the rest is about the line itself
const DATA=0,PART_=1,PING=2,PONG=3,HELLO=4,WHO=5,AWAY=6,BACK=7,BYE=8;
let side=0,role='',slot=0, // side 1: this page hosts, 2: it joins. role: the same once a line stands
 turn=0,patience=8,wait=[],up={},out=[],who={},tick=0,last=0;
const st={view:'',why:'',cam:''};let shown=null;
const tell=(from,kind,data)=>out.push([from,kind,data||new Uint8Array(0)]);
const post=(l,b)=>{try{if(l.ch.readyState==='open'){l.ch.send(b);return true}}catch(e){}return false};
function line(guest){const pc=new RTCPeerConnection({iceServers:[]}),ch=pc.createDataChannel('n',{negotiated:true,id:0,ordered:true}),l={pc,ch,guest,heard:0,rtt:0,parts:[],size:0,away:0,made:now(),up:false};
 ch.binaryType='arraybuffer';ch.onopen=()=>{l.heard=now();if(!guest){post(l,Uint8Array.of(HELLO,l.slot,me))}beat()};ch.onclose=()=>gone(l);
 ch.onmessage=e=>{if(e.data instanceof ArrayBuffer&&e.data.byteLength)hear(l,new Uint8Array(e.data))};pc.onconnectionstatechange=()=>{if(l.up&&(pc.connectionState==='failed'||pc.connectionState==='closed'))gone(l)};return l}
function hear(l,b){l.heard=now();const k=b[0],s=guestSlot(l);
 if(k===PING&&b.length===9){const q=b.slice();q[0]=PONG;post(l,q)}
 else if(k===PONG&&b.length===9){const t=now()-new DataView(b.buffer,b.byteOffset).getFloat64(1);if(t>=0&&t<60000)l.rtt=l.rtt?l.rtt*.7+t*.3:t}
 else if(k===HELLO&&b.length===3&&!l.up){if(l.guest){if(b[1]<1||b[1]>=MOST)return;slot=b[1];post(l,Uint8Array.of(HELLO,slot,me));who={0:b[2],[slot]:me};stand(l,0)}else{who[l.slot]=b[2];stand(l,l.slot);roll()}}
 else if(!l.up)return;
 else if(k===DATA||k===PART_){l.parts.push(b.subarray(1));l.size+=b.length-1;if(l.size>HEAP)return gone(l);if(k===DATA){let d=l.parts[0];if(l.parts.length>1){d=new Uint8Array(l.size);let i=0;for(const p of l.parts){d.set(p,i);i+=p.length}}l.parts=[];l.size=0;tell(s,0,d)}}
 else if(k===WHO&&l.guest){who={};for(let i=1;i+1<b.length;i+=2)if(b[i]<MOST)who[b[i]]=b[i+1]}
 else if(k===AWAY&&b.length===2){l.away=now()+b[1]*1000;tell(s,3,Uint8Array.of(1))}
 else if(k===BACK){l.away=0;tell(s,3,Uint8Array.of(0))}
 else if(k===BYE)gone(l)}
const guestSlot=l=>l.guest?0:l.slot;
const roll=()=>{who[0]=me;const b=[WHO];for(const s in who)b.push(+s,who[s]);for(const s in up)post(up[s],Uint8Array.from(b))};
function stand(l,s){l.up=true;clearTimeout(l.end);up[s]=l;wait=wait.filter(x=>x!==l);tell(s,1);if(l.guest)role='guest';else role='host';st.view='up';st.why='';shown=null;draw();if(document.hidden)leave()}
// Closing one connection holds up the data of all others in Chrome for up to three seconds. So it rests until nobody else is on the line
let rest=[];const tidy=()=>{if(Object.keys(up).length&&rest.length<12)return;for(const p of rest)try{p.close()}catch(e){}rest=[]};
function gone(l){if(l.dead)return;l.dead=true;clearTimeout(l.end);l.ch.onclose=l.ch.onmessage=l.ch.onopen=l.pc.onconnectionstatechange=null;const s=guestSlot(l);
 post(l,Uint8Array.of(BYE));rest.push(l.pc);setTimeout(tidy,150);wait=wait.filter(x=>x!==l);if(up[s]===l){delete up[s];if(l.guest)who={};else{delete who[s];roll()}tell(s,2)}}
// once a second a sign of life. If this page itself was held up, nobody else is blamed for the pause
function beat(){if(tick)return;last=now();tick=setInterval(()=>{const t=now(),pause=t-last;last=t;const all=Object.values(up);if(!all.length&&!wait.length){clearInterval(tick);tick=0;return}
 const p=new Uint8Array(9);p[0]=PING;new DataView(p.buffer).setFloat64(1,t);
 for(const l of all){if(pause>1500){l.heard=Math.min(t,l.heard+pause);if(l.away)l.away+=pause}post(l,p);if(l.away?t>l.away:t-l.heard>QUIET)gone(l)}},1000)}
const leave=()=>{for(const l of Object.values(up))post(l,Uint8Array.of(AWAY,patience))};
document.addEventListener('visibilitychange',()=>{if(document.hidden)leave();else{for(const l of Object.values(up))post(l,Uint8Array.of(BACK));if(awake)light(true)}});
addEventListener('pagehide',()=>{for(const l of Object.values(up))post(l,Uint8Array.of(BYE))});
function send(to,s){let b;if(typeof s==='string'){b=new Uint8Array(s.length/2+1);for(let i=1,k=0;i<b.length;i++,k+=2){const x=s.charCodeAt(k),y=s.charCodeAt(k+1);b[i]=(x<58?x-48:x-87)<<4|(y<58?y-48:y-87)}}else{b=new Uint8Array(s.length+1);b.set(s,1)}
 for(const k in up)if(to<0||to==k){let i=1;for(;b.length-i>PART;i+=PART){const p=b.slice(i-1,i+PART);p[0]=PART_;post(up[k],p)}const p=i===1?b:b.slice(i-1);p[0]=DATA;post(up[k],p)}}
// everything since the last call in one piece: from, kind (0 message, 1 new, 2 gone, 3 away or back), length, bytes
function take(){if(!out.length)return null;let n=0;for(const q of out)n+=6+q[2].length;const b=new Uint8Array(n),v=new DataView(b.buffer);let i=0;for(const [f,k,d] of out){b[i]=f;b[i+1]=k;v.setUint32(i+2,d.length,true);b.set(d,i+6);i+=6+d.length}out=[];return b}
async function gather(l,from,guest){ // waits until half a second brings no further address, at most 3 s. Some browsers never say that they are through
 const list=[];let done,calm;const full=new Promise(r=>done=r);l.pc.onicecandidate=e=>{if(!e.candidate||!e.candidate.candidate){done();return}const a=address(e.candidate.candidate);if(a){list.push(a);clearTimeout(calm);calm=setTimeout(done,500)}};
 l.pc.addEventListener('icegatheringstatechange',()=>{if(l.pc.iceGatheringState==='complete')done()});await l.pc.setLocalDescription(from);await Promise.race([full,new Promise(r=>setTimeout(r,3000))]);
 const s=l.pc.localDescription.sdp,g=r=>(r.exec(s)||[])[1]||'';const o={guest,id:l.id,ufrag:g(/a=ice-ufrag:(\S+)/),pwd:g(/a=ice-pwd:(\S+)/),fp:unhex(g(/a=fingerprint:sha-256 ([0-9A-F:]+)/i).replace(/:/g,'')),active:/a=setup:active/.test(s),c:best(list)};
 if(!o.c.length)throw'nonet';if(o.fp.length!==32||[...o.ufrag+o.pwd].some(c=>!ICE.includes(c)))throw'old_browser';l.code=pack(o,build());return l}
const why=(e,or)=>typeof e==='string'?e:or;
// what went wrong, in the words of the player
const SAY={empty:'There is no text yet. Paste the code first.',foreign:'This is not a code to play together.',short:'The end of the code is missing. Copy all of it.',broken:'This code is damaged. Try again.',version:'Both need the newest version. Restart the game on both.',
 host_code:'This is the code of a host. You need the one your friend got after scanning yours.',guest_code:'This is the code of a guest. You need the code of the host.',late:'This answers an older code of yours. Your friend scans the new one first.',
 noline:'The phones do not reach each other. Use the same Wi-Fi, not a guest network, or the hotspot of one of the phones. Then your friend starts again too.',nonet:'There is no network here. Turn on Wi-Fi, then start again.',old_browser:'This browser cannot do it. Use the newest Safari or Chrome.',noload:'A part of the game could not be loaded. Connect to the internet once, then try again.'};
// ---------------------------------------------------------------- the host
async function offer(){const t=turn;st.view='make';shown=null;draw();try{if(Object.keys(up).length>=MOST-1){st.view='full';return}
  const l=line(false);l.id=crypto.getRandomValues(new Uint16Array(1))[0];await gather(l,await l.pc.createOffer(),false);if(t!==turn){gone(l);return}
  wait.push(l);while(wait.length>3)gone(wait[0]);shown=l;st.view='code'}catch(e){if(t===turn){st.view='';st.why=why(e,'old_browser')}}draw()}
async function answer(l,o){const t=turn;l.busy=true;l.slot=[1,2,3].find(s=>!up[s]&&!wait.some(x=>x!==l&&x.slot===s));stopCam();st.view='connect';st.why='';draw();beat();
 l.end=setTimeout(()=>fail(l,t),TRY);try{await l.pc.setRemoteDescription({type:'answer',sdp:sdp(o)})}catch(e){fail(l,t)}}
function fail(l,t){if(l.up||l.dead)return;gone(l);if(t===turn)offer().then(()=>{if(t===turn)st.why='noline'})}
// ---------------------------------------------------------------- the guest
async function join(o){const t=++turn;for(const x of wait.slice())gone(x);stopCam();st.view='make';st.why='';draw();try{const l=line(true);l.id=o.id;await l.pc.setRemoteDescription({type:'offer',sdp:sdp(o)});await gather(l,await l.pc.createAnswer(),true);if(t!==turn){gone(l);return}
  wait.push(l);shown=l;st.view='code';beat();
  // the browser soon gives up on addresses that do not answer, but the host may need a minute to read this code: try them again and again
  l.again=setInterval(()=>{if(l.up||l.dead){clearInterval(l.again);return}for(const c of lines(o))l.pc.addIceCandidate({candidate:c,sdpMid:'0',sdpMLineIndex:0}).catch(()=>{})},4000)}catch(e){if(t===turn){st.view='';st.why=why(e,'old_browser')}}draw()}
// a code that was read or pasted
function got(text){const o=unpack(text,build());if(o.why){st.why=o.why;return false}
 if(side===1){if(!o.guest){st.why='host_code';return false}const l=wait.find(x=>x.id===o.id&&!x.busy);if(!l){st.why='late';return false}answer(l,o);return true}
 if(o.guest){st.why='guest_code';return false}join(o);return true}
// ---------------------------------------------------------------- the camera. It runs only while the page scans
let stream=null,scan=0,video=null,reader,jsq=null;
function stopCam(){scan++;if(stream)for(const t of stream.getTracks())t.stop();stream=null;if(video){video.srcObject=null}}
async function open(){const m=navigator.mediaDevices;if(!m||!m.getUserMedia)throw'none';
 try{return await m.getUserMedia({audio:false,video:{facingMode:{ideal:'environment'},width:{ideal:1280},height:{ideal:720}}})}catch(e){const n=e&&e.name;throw n==='NotAllowedError'||n==='SecurityError'?'denied':n==='NotReadableError'||n==='AbortError'?'busy':'none'}}
const load=n=>NSO.part(n).then(u=>new Promise((r,x)=>{const s=document.createElement('script');s.src=u;s.onload=r;s.onerror=()=>x('noload');document.head.append(s)}));
async function eye(){if(reader===undefined){reader=null;try{if(window.BarcodeDetector&&(await BarcodeDetector.getSupportedFormats()).includes('qr_code'))reader=new BarcodeDetector({formats:['qr_code']})}catch(e){}}if(!reader&&!window.jsQR)await(jsq=jsq||load('jsqr.js').catch(e=>{jsq=null;throw'noload'}))}
// one look with our own reader: the whole picture, then its middle in two sizes
function glance(v,c,x,i){const w=v.videoWidth,h=v.videoHeight,z=[1,.62,.8][i%3],sw=z===1?w:Math.min(w,h)*z,sh=z===1?h:sw,k=Math.min(1,720/Math.max(sw,sh));c.width=sw*k|0;c.height=sh*k|0;x.drawImage(v,(w-sw)/2,(h-sh)/2,sw,sh,0,0,c.width,c.height);
 const q=window.jsQR&&jsQR(x.getImageData(0,0,c.width,c.height).data,c.width,c.height,{inversionAttempts:'dontInvert'});return q?q.data:''}
async function scanNow(){const t=turn;stopCam();const n=scan;st.view='camera';st.why='';draw();let s;
 try{await eye();s=await open()}catch(e){if(t===turn&&n===scan){st.cam=e;st.view=side===1&&shown?'code':'nocam';if(e==='noload')st.why='noload';draw()}return}
 if(t!==turn||n!==scan){for(const x of s.getTracks())x.stop();return}
 stream=s;st.cam='ok';st.view='scan';const track=s.getVideoTracks()[0];draw();video.srcObject=s;const f=(track.getSettings&&track.getSettings().facingMode)||'';video.style.transform=f==='environment'||me===1||me===2||me===3?'none':'scaleX(-1)';
 track.onended=()=>{if(n===scan){stopCam();st.view=side===1&&shown?'code':'nocam';st.cam='busy';draw()}};video.play().catch(()=>{});
 const c=document.createElement('canvas'),x=c.getContext('2d',{willReadFrequently:true});let i=0;
 while(n===scan){await new Promise(r=>setTimeout(r,90));if(n!==scan)return;if(!video.videoWidth||video.readyState<2)continue;let found=[];
  if(reader)try{found=(await reader.detect(video)).map(q=>q.rawValue)}catch(e){reader=null;await eye().catch(()=>{});continue}
  else{const q=glance(video,c,x,i++);if(q)found=[q]}
  if(n!==scan)return;for(const q of found)if(got(q))return}}
// a phone that waits for the other one must not switch its screen off
let lock=null,awake=false;async function light(on){awake=on;try{if(!on){const l=lock;lock=null;if(l)await l.release()}else if(!lock&&navigator.wakeLock&&!document.hidden){lock=await navigator.wakeLock.request('screen');lock.onrelease=()=>{lock=null};if(!awake)light(false)}}catch(e){}}
// ---------------------------------------------------------------- what lies over the drawn page: the code or the camera picture
let box=null,paper=null,drawn='',area=null;
const tag=(n,css,to)=>{const e=document.createElement(n);e.style.cssText=css;to.append(e);return e};
function draw(){const on=area&&(st.view==='scan'||st.view==='code'&&shown);
 if(!box){box=tag('div','position:fixed;z-index:4;overflow:hidden;border-radius:4px;background:#fff;pointer-events:none;display:none',document.body);paper=tag('canvas','position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);image-rendering:pixelated',box);paper.setAttribute('role','img');paper.setAttribute('aria-label','Code to join');
  video=tag('video','position:absolute;inset:0;width:100%;height:100%;object-fit:cover;background:#070c10',box);video.muted=true;video.playsInline=true;video.setAttribute('playsinline','');video.setAttribute('muted','')}
 box.style.display=on?'block':'none';if(!on)return;Object.assign(box.style,{left:area[0]*100+'%',top:area[1]*100+'%',width:area[2]*100+'%',height:area[3]*100+'%'});
 const cam=st.view==='scan';video.style.display=cam?'block':'none';paper.style.display=cam?'none':'block';if(cam)return;
 const d=window.nsDots?nsDots():window.devicePixelRatio||1,side=Math.min(area[2]*innerWidth,area[3]*innerHeight)*d|0,key=shown.code+side;if(key===drawn)return;const m=qr(shown.code);if(!m)return;drawn=key;const n=m.length+8,p=Math.max(1,side/n|0);
 paper.width=paper.height=n*p;paper.style.width=paper.style.height=n*p/d+'px';const x=paper.getContext('2d');x.fillStyle='#fff';x.fillRect(0,0,n*p,n*p);x.fillStyle='#000';m.forEach((r,j)=>r.forEach((v,i)=>{if(v)x.fillRect((i+4)*p,(j+4)*p,p,p)}))}
// ---------------------------------------------------------------- the same as text, with the panel of page/backup.js
function text(which){const P=nsBack.parts,b=P.button,shut=b('Close',P.close);
 if(which==='show'){if(!shown)return;const code=shown.code,yes=()=>P.note('Copied. Send it to your friend.'),no=()=>{if(P.old(code))yes();else{P.field().focus();P.field().select();P.note('Hold the text and choose Copy.')}};
  const list=[b('Copy',()=>{try{navigator.clipboard.writeText(code).then(yes,no)}catch(e){no()}},true)];if(navigator.share)list.push(b('Share',()=>navigator.share({text:code}).catch(()=>{})));if(side===1)list.push(b('Paste their code',()=>text('ask')));
  P.panel('Your code as text',[...list,shut],true);P.field().value=code;P.field().setAttribute('aria-label','Your code');P.note(side===1?'Send it to one friend. They send you a code back.':'Send it back to the host, and stay on this page.');return}
 const check=()=>{const f=P.field();if(!f)return;if(got(f.value))P.close();else P.note(SAY[st.why]||'This code does not work.',true)},paste=()=>{const no=()=>{P.field().focus();P.note('Hold the field and choose Paste.')};try{navigator.clipboard.readText().then(t=>{if(P.field()){P.field().value=t;check()}},no)}catch(e){no()}},list=[];
 if(navigator.clipboard&&navigator.clipboard.readText)list.push(b('Paste',paste,true));list.push(b('Use the code',check,!list.length),shut);P.panel(side===1?'The code of your friend':'The code of the host',list);P.field().placeholder='The code goes here. It starts with '+(side===1?'NSG.':'NSH.');P.field().setAttribute('aria-label','Code');P.field().addEventListener('paste',()=>setTimeout(check,50))}
return{glance,pack,unpack,sdp,address,best,qr,crc, // these are pure, see bake/test_code.mjs
 able:()=>typeof RTCPeerConnection==='function',
 // the camera is asked for first: only then Safari and Chrome name the real addresses of this device
 async host(){light(true);const t=++turn;side=1;st.why='';if(!st.cam){st.view='camera';try{const s=await open();for(const x of s.getTracks())x.stop();st.cam='ok'}catch(e){st.cam=e}if(t!==turn)return}await offer()},
 join(){light(true);turn++;side=2;for(const l of wait.slice())gone(l);shown=null;scanNow()},
 more(){turn++;if(shown&&now()-shown.made<60000){st.view='code';draw()}else offer()},fresh(){turn++;st.why='';offer()},scan(){scanNow()},
 back(){turn++;stopCam();st.why='';st.view=shown?'code':side===2?'nocam':'';draw()},
 // leaves the page of meeting up, the lines stay
 hide(){turn++;stopCam();for(const l of wait.slice())gone(l);shown=null;st.view=st.why='';area=null;draw();nsBack.parts.close()},
 close(){light(false);nsLink.hide();for(const l of Object.values(up))gone(l);up={};who={};out=[];role='';side=slot=0;st.cam=st.cam==='ok'?'ok':''},
 look:()=>JSON.stringify([st.view,SAY[st.why]||'',st.cam,shown?Math.floor((now()-shown.made)/1000):0,shown&&now()-shown.made>OLD*1000?1:0]),
 place(x,y,w,h){area=w>0?[x,y,w,h]:null;draw()},text,got,send,take,patience(n){patience=n},slot:()=>slot,role:()=>role,
 who:()=>Object.keys(who).map(s=>s+':'+(KINDS[who[s]]||KINDS[0])).join(','),rtt:s=>up[s]?Math.round(up[s].rtt*10)/10:-1,code:()=>shown?shown.code:'',
 stats:async()=>{const r=[];for(const s in up)(await up[s].pc.getStats()).forEach(q=>{if(q.type==='candidate-pair'&&q.nominated)r.push([s,q.state,q.currentRoundTripTime])});return r}}
})();
