// The codes of "Play together" (page/link.js): thousands of good, damaged and forged ones, and the QR writer against the QR reader.
// node bake/test_code.mjs
import fs from 'fs';import vm from 'vm';
const here=import.meta.dirname+'/../page/',none=()=>{},el=()=>({style:{},append:none,setAttribute:none});
const box={console,navigator:{userAgent:'iPhone'},document:{addEventListener:none,createElement:el,body:{append:none}},addEventListener:none,performance,setTimeout,clearTimeout,crypto,BUILD:'0123456789abcdef'};box.window=box;box.self=box;
vm.createContext(box);for(const n of ['link.js','jsqr.js'])vm.runInContext(fs.readFileSync(here+n,'utf8'),box);const L=box.nsLink,jsQR=box.jsQR;
let seed=7;const rnd=n=>{seed=Math.imul(seed^seed>>>15,2246822519)+0x9E3779B9|0;return((seed^seed>>>13)>>>0)%n},pick=a=>a[rnd(a.length)];
let ok=0,bad=0;const want=(s,b)=>{if(b)ok++;else if(bad++<20)console.log('FAILED',s)};
const ICE='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/',word=n=>Array.from({length:n},()=>pick([...ICE])).join(''),raw=n=>Uint8Array.from({length:n},()=>rnd(256)),B='01234567';
const cand=()=>{const t=rnd(3),p=1+rnd(65535);if(t===0)return{t,a:Uint8Array.from(pick([[192,168,rnd(256),rnd(256)],[10,rnd(256),rnd(256),rnd(256)],[172,16+rnd(16),rnd(256),rnd(256)],[172,20,10,rnd(256)],[169,254,1,rnd(256)],[100,64+rnd(64),0,1]])),p};const a=raw(16);if(t===2)a[0]=0xfc|rnd(2);return{t,a,p}};
const make=(n=1+rnd(4))=>({guest:!!rnd(2),active:!!rnd(2),id:rnd(65536),ufrag:word(4+rnd(5)),pwd:word(22+rnd(11)),fp:raw(32),c:Array.from({length:n},cand)});
const same=(a,b)=>JSON.stringify([a.guest,a.active,a.id,a.ufrag,a.pwd,[...a.fp],a.c.map(c=>[c.t,[...c.a],c.p])])===JSON.stringify([b.guest,b.active,b.id,b.ufrag,b.pwd,[...b.fp],b.c?.map(c=>[c.t,[...c.a],c.p])]);
// whatever comes out must build a description with nothing in it but what belongs there
const LINE=/^(v=0|o=- 1 2 IN IP4 127\.0\.0\.1|s=-|t=0 0|a=group:BUNDLE 0|m=application 9 UDP\/DTLS\/SCTP webrtc-datachannel|c=IN IP4 0\.0\.0\.0|a=ice-ufrag:[A-Za-z0-9+/]{4,32}|a=ice-pwd:[A-Za-z0-9+/]{22,64}|a=fingerprint:sha-256 ([0-9A-F]{2}:){31}[0-9A-F]{2}|a=setup:(active|passive|actpass)|a=mid:0|a=sctp-port:5000|a=max-message-size:65536|a=candidate:\d 1 udp \d+ (((10|127|192|172|169|100)\.\d+\.\d+\.\d+)|[0-9a-f-]{36}\.local|f[cd][0-9a-f]{2}(:[0-9a-f]{4}){7}) \d+ typ host|)$/;
const clean=o=>L.sdp(o).split('\r\n').every(l=>LINE.test(l));
for(let i=0;i<5000;i++){const o=make(),t=L.pack(o,B),q=L.unpack(t,B);want('there and back '+i,!q.why&&same(o,q)&&clean(q)&&/^NS[HG]-[0-9A-Z]+-$/.test(t));if(i<300){want('messenger',same(o,L.unpack('  Hello, join me: '+t.toLowerCase().replace(/(.{40})/g,'$1\n')+' bye',B)));want('other build',L.unpack(t,'76543210').why==='version')}}
const whys={};let through=0;
for(let i=0;i<40000;i++){let t=L.pack(make(),B);const how=rnd(7),k=rnd(t.length);
 if(how===0)t=t.slice(0,k);else if(how===1)t=t.slice(0,k)+pick([...'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-$<"\u{1F408}\0'])+t.slice(k+1);else if(how===2)t=t.slice(0,k)+t.slice(k+1+rnd(30));else if(how===3)t=t.slice(0,k)+word(1+rnd(20))+t.slice(k);else if(how===4)t='NSH-'+word(rnd(300)).toUpperCase()+'-';else if(how===5)t=[...raw(rnd(500))].map(x=>String.fromCharCode(x*pick([1,1,257]))).join('');else{const a=[...t],j=4+rnd(t.length-5),z=4+rnd(t.length-5);[a[j],a[z]]=[a[z],a[j]];t=a.join('')}
 try{const q=L.unpack(t,B);if(q.why){whys[q.why]=(whys[q.why]||0)+1;want('only a key',/^[a-z]+$/.test(q.why)&&Object.keys(q).length===1)}else{through++;want('damaged but accepted: must be the same code again',how!==4&&how!==5&&clean(q))}}catch(e){want('throws '+e,false)}}
// forged: the checksum is right, the inside is not
const A='0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ',LONG=[0,2,4,5,7,8,10,11,13,14],wrap=(b,g)=>{b=[...b];const k=L.crc(Uint8Array.from(b));b.push(k>>>24,k>>16&255,k>>8&255,k&255);let s='';for(let i=0;i<b.length;i+=9){const p=b.slice(i,i+9);let v=0n,t='';for(const x of p)v=v<<8n|BigInt(x);for(let q=LONG[p.length];q--;){t=A[Number(v%36n)]+t;v/=36n}s+=t}return(g?'NSG-':'NSH-')+s+'-'};
const open=t=>{const s=t.slice(4,-1),o=[];for(let i=0;i<s.length;i+=14){const p=s.slice(i,i+14),n=LONG.indexOf(p.length);let v=0n;for(const c of p)v=v*36n+BigInt(A.indexOf(c));for(let k=n;k--;)o.push(Number(v>>BigInt(8*k)&255n))}return o.slice(0,-4)};
let odd=0;for(let i=0;i<40000;i++){const o=make(),b=open(L.pack(o,B)),h=rnd(4);if(h===0)b[rnd(b.length)]=rnd(256);else if(h===1)b.length=10+rnd(b.length-10);else if(h===2)b.push(...raw(1+rnd(20)));else for(let k=0;k<5;k++)b[6+rnd(b.length-6)]=rnd(256);
 try{const q=L.unpack(wrap(b,o.guest),B);if(!q.why){odd++;want('forged: clean description',clean(q)&&q.c.length>0&&q.c.length<9&&q.c.every(c=>c.p>0))}}catch(e){want('forged throws '+e,false)}}
{const o=make(1);o.c=[{t:0,a:Uint8Array.of(8,8,8,8),p:53}];want('an address outside is refused',L.unpack(L.pack(o,B),B).why==='broken');o.c=[{t:2,a:Uint8Array.from([32,1,...raw(14)]),p:53}];want('IPv6 outside is refused',L.unpack(L.pack(o,B),B).why==='broken')}
for(const x of [undefined,null,0,{},[],'NSH--','NSH-','NSG-0-','NS','-'.repeat(9999)])try{want('nothing useful',!!L.unpack(x,B).why)}catch(e){want('throws on '+x,false)}
// addresses as browsers write them
const ad=(ip,x='')=>L.address(`candidate:1 1 udp 2113937151 ${ip} 50972 typ host generation 0${x}`);want('v4',[...ad('192.168.1.7').a].join()==='192,168,1,7');want('public',ad('93.184.216.34')===null);want('mdns',ad('7d7e1893-c6cd-4c95-b30a-431032c6527a.local').t===1);want('v6 ours',ad('fd12:3456::1').t===2&&ad('fd12:3456::1').a[15]===1);want('v6 public',ad('2003:ab::1')===null);want('v6 odd',ad('fd::1::2')===null&&ad('::ffff:1.2.3.4')===null);
want('tcp',L.address('candidate:1 1 tcp 1518280447 192.168.1.7 9 typ host tcptype active')===null);want('relay',L.address('candidate:1 1 udp 1 192.168.1.7 9 typ srflx raddr 0.0.0.0')===null);want('nonsense',L.address('')===null);
// the QR code: read back by the reader, also turned and with noise. How large is it?
const vers={};let read=0,noisy=0;const N=60;for(let i=0;i<N;i++){const o=make(1+i%5),t=L.pack(o,B),m=L.qr(t),n=m.length,v=(n-17)/4;vers[v]=(vers[v]||0)+1;
 const s=5,W=(n+8)*s,img=new Uint8ClampedArray(W*W*4),shot=(turn,noise)=>{for(let y=0;y<W;y++)for(let x=0;x<W;x++){const c=Math.cos(turn),q=Math.sin(turn),X=(x-W/2)*c-(y-W/2)*q+W/2,Y=(x-W/2)*q+(y-W/2)*c+W/2,i=(X/s|0)-4,j=(Y/s|0)-4,g=(m[j]&&m[j][i]?30:225)+(noise?rnd(noise)-noise/2:0),k=(y*W+x)*4;img[k]=img[k+1]=img[k+2]=g;img[k+3]=255}const r=jsQR(img,W,W,{inversionAttempts:'dontInvert'});return r&&r.data===t};
 if(shot(0,0))read++;if(shot(.12,90))noisy++}
want('QR codes read back',read===N);want('QR turned and noisy',noisy>N*.9);
for(let v=1;v<=330;v+=7){const t='A'.repeat(v),m=L.qr(t);if(!m){want('too long',v>300);continue}const n=m.length,s=4,W=(n+8)*s,img=new Uint8ClampedArray(W*W*4).fill(255);m.forEach((r,y)=>r.forEach((b,x)=>{if(b)for(let j=0;j<s;j++)for(let i=0;i<s;i++){const k=(((y+4)*s+j)*W+(x+4)*s+i)*4;img[k]=img[k+1]=img[k+2]=0}}));want('QR of length '+v,jsQR(img,W,W)?.data===t)}
const typical=make(1);typical.ufrag=word(4);typical.pwd=word(24);typical.c=[{t:0,a:Uint8Array.of(192,168,1,7),p:50972}];const big={...typical,c:[0,0,0,0,1,1,2,2].map(t=>({t,a:t===0?Uint8Array.of(10,rnd(256),1,rnd(256)):t===1?raw(16):Uint8Array.from([0xfd,...raw(15)]),p:999+rnd(999)}))};
for(const [n,o] of [['typical',typical],['with one hidden name',{...typical,c:[{t:1,a:raw(16),p:5}]}],['largest',big]]){const t=L.pack(o,B);console.log(n+':',t.length,'signs, QR version',(L.qr(t).length-17)/4)}
console.log('damaged',JSON.stringify(whys),'unharmed',through,'forged and still sound',odd,'versions',JSON.stringify(vers),'read',read+'/'+N,'noisy',noisy+'/'+N);console.log(`${ok} fine, ${bad} FAILED`);process.exit(bad?1:0);
