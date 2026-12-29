// App icon: the 9 of the title font as metal, lit and rusted pixel by pixel. make(name) returns a 1024 canvas.
const N=1024,cl=(x,a=0,b=1)=>x<a?a:x>b?b:x,ss=(a,b,x)=>{x=cl((x-a)/(b-a));return x*x*(3-2*x)},mix=(a,b,t)=>a+(b-a)*t,mx=(a,b,t)=>[mix(a[0],b[0],t),mix(a[1],b[1],t),mix(a[2],b[2],t)];
const hs=(x,y)=>{let h=Math.imul(x,374761393)^Math.imul(y,668265263);h=Math.imul(h^h>>>13,1274126177);return((h^h>>>16)>>>0)/4294967295};
const vn=(x,y)=>{const i=Math.floor(x),j=Math.floor(y),u=x-i,v=y-j,a=u*u*(3-2*u),b=v*v*(3-2*v);return mix(mix(hs(i,j),hs(i+1,j),a),mix(hs(i,j+1),hs(i+1,j+1),a),b)};
const fb=(x,y,o=5)=>{let s=0,a=.5,t=0;for(let k=0;k<o;k++){s+=a*vn(x,y);t+=a;a*=.5;x=x*2.03+17.1;y=y*2.03+9.2}return s/t};
// distance to the nearest pixel outside the mask
function dist(m){const INF=1e9,f=new Float32Array(N*N);for(let i=0;i<N*N;i++)f[i]=m[i]>.5?INF:0;const d=new Float32Array(N),v=new Int32Array(N),z=new Float32Array(N+1),g=new Float32Array(N);
 const one=(get,set)=>{for(let q=0;q<N;q++)g[q]=get(q);let k=0;v[0]=0;z[0]=-INF;z[1]=INF;for(let q=1;q<N;q++){let s;do{const p=v[k];s=((g[q]+q*q)-(g[p]+p*p))/(2*q-2*p)}while(s<=z[k]&&--k>-1);k++;v[k]=q;z[k]=s;z[k+1]=INF}k=0;for(let q=0;q<N;q++){while(z[k+1]<q)k++;d[q]=(q-v[k])**2+g[v[k]]}for(let q=0;q<N;q++)set(q,d[q])};
 for(let x=0;x<N;x++)one(q=>f[q*N+x],(q,w)=>f[q*N+x]=w);for(let y=0;y<N;y++)one(q=>f[y*N+q],(q,w)=>f[y*N+q]=w);for(let i=0;i<N*N;i++)f[i]=Math.sqrt(f[i]);return f}
function mask(draw,blur=0){const c=new OffscreenCanvas(N,N),x=c.getContext('2d');if(blur)x.filter=`blur(${blur}px)`;x.fillStyle='#fff';x.strokeStyle='#fff';draw(x);const p=x.getImageData(0,0,N,N).data,m=new Float32Array(N*N);for(let i=0;i<N*N;i++)m[i]=p[i*4+3]/255;return m}
const nine=(o={})=>x=>{const s=o.size||1010;x.font=`${s}px Stencil`;const t=x.measureText('9'),w=t.actualBoundingBoxRight+t.actualBoundingBoxLeft,h=t.actualBoundingBoxAscent+t.actualBoundingBoxDescent;
 x.save();x.translate(512+(o.x||0)+(o.dx||0),512+(o.y||0)+(o.dy||0));x.rotate(o.rot||0);x.fillText('9',-w/2+t.actualBoundingBoxLeft,h/2-t.actualBoundingBoxDescent);
 if(o.ears){const T=-h/2,W=w/2;for(const s of[-1,1]){x.beginPath();x.moveTo(s*W*.97,T+120);x.lineTo(s*W*.95,T-128);x.lineTo(s*W*.34,T+6);x.lineTo(s*W*.34,T+60);x.lineTo(s*W*.6,T+100);x.fill()}}x.restore()};
const RUST=[[48,26,20],[104,52,30],[164,82,38],[214,136,70]];
const rustcol=(x,y)=>{const a=fb(x*9+3,y*9,5),b=fb(x*40,y*40+7,3);let c=mx(RUST[0],RUST[1],ss(.3,.55,a));c=mx(c,RUST[2],ss(.48,.7,a)*.85);return mx(c,RUST[3],ss(.66,.8,b)*.5)};
// one surface: {steel:[r,g,b], rust:0..1, paint:[r,g,b]|null, chip:0..1}; e = closeness to an edge 0..1
function surf(o,x,y,e,seed){const X=x+seed,Y=y+seed*1.7,big=fb(X*3.2,Y*3.2,6),drip=fb(X*16,Y*1.6,4);let k=big*.68+drip*.32+e*(o.edge??.16);const r=ss(1-o.rust*.78-.09,1-o.rust*.78+.05,k+.2);
 const br=vn(X*3,Y*330)*.6+vn(X*9,Y*160)*.4,pit=fb(X*60,Y*60,2),scr=ss(.985,1,vn((X+Y*.35)*90,(Y-X*.35)*3.1));const q0=o.calm||1;let c=o.steel.map(v=>v*(.97+(.34*br-.17)*q0)*(1-.25*q0*q0*ss(.55,.75,fb(X*7,Y*7+4,4))));c=mx(c,[232,238,238],o.calm?0:scr*.55);let metal=1,h=br*.5*q0*q0;
 const rc=rustcol(X,Y);c=mx(c,rc,r);metal*=1-r*.93;h+=r*(1.6+fb(X*46,Y*46,3)*5)-ss(.6,.75,pit)*r*1.6;
 if(o.paint){const q=fb(X*5.5+31,Y*5.5,6)*.8+fb(X*30,Y*30,2)*.2+e*.17,p=1-ss(1-o.chip*.62-.012,1-o.chip*.62+.012,q+.13);const near=ss(1-o.chip*.62-.1,1-o.chip*.62,q+.13);let pc=o.paint.map(v=>v*(.86+.22*fb(X*4,Y*4+50,4)));pc=mx(pc,[104,50,26],near*.42+ss(.6,.78,drip)*.28);c=mx(c,pc,p);metal*=1-p*.88;h=mix(h,4.5+fb(X*70,Y*70,2)*.7,p)}
 return{c,metal,h,r}}
const LOOK={
 final:{title:'Simple steel',plain:1,plate:{steel:[42,53,59],rust:.05,edge:.05,calm:.45},nine:{steel:[212,219,220],rust:.18,edge:.18,calm:.5},bevel:30,size:1060},
 steel:{title:'Worn steel',plate:{steel:[44,55,61],rust:.2,edge:.1},nine:{steel:[206,214,216],rust:.235,edge:.17},bevel:28},
 rust:{title:'Rusted iron',plate:{steel:[36,46,51],rust:.1,edge:.1},nine:{steel:[190,190,184],rust:.37,edge:.13},bevel:30},
 cut:{title:'Cut out of the plate',plate:{steel:[104,116,121],rust:.27,edge:.12},cut:1,glow:[255,146,48],bevel:16},
 cream:{title:'Sprayed on, chipped',plate:{steel:[66,78,82],rust:.29,edge:.08},spray:{paint:[240,230,206],chip:.43}},
 red:{title:'Red enamel',plate:{steel:[42,52,57],rust:.17,edge:.1},nine:{steel:[190,196,196],rust:.3,edge:.1,paint:[204,52,36],chip:.44},bevel:26},
 ears:{title:'With cat ears',plate:{steel:[40,51,57],rust:.18,edge:.1},nine:{steel:[210,216,214],rust:.25,edge:.16},bevel:26,ears:1,size:900,y:50}};
function make(name){const L=LOOK[name],g={size:L.size,y:L.y,ears:L.ears},M=mask(nine(g)),D=dist(M),inv=M.map(v=>1-v),DO=dist(inv);const sh=mask(nine({...g,dx:16,dy:30}),20),ao=mask(nine(g),9),gl=mask(nine(g),60);
 const RV=[[92,92],[932,92],[92,932],[932,932]],H=new Float32Array(N*N),C=new Float32Array(N*N*3),K=new Float32Array(N*N),Q=new Float32Array(N*N);
 for(let j=0;j<N;j++)for(let i=0;i<N;i++){const p=j*N+i,x=i/N,y=j/N,m=M[p];let hp=0,rim=Math.min(i,j,N-1-i,N-1-j),rv=0,rd=1e9;for(const r of RV)rd=Math.min(rd,Math.hypot(i-r[0],j-r[1]));
  hp+=L.plain?18:ss(0,22,rim)*18;const gro=Math.abs(rim-44);if(!L.plain)hp-=(1-ss(3,9,gro))*7;if(rd<25&&!L.plain){hp+=Math.sqrt(1-(rd/25)**2)*20;rv=1}
  const pe=Math.max(L.plain?0:1-ss(0,70,rim),L.plain?0:(1-ss(25,62,rd))*.9,L.nine?(1-ss(0,60,DO[p]))*.5:L.cut?1-ss(0,46,DO[p]):0),a=surf(L.plate,x,y,pe,2.3);let c=a.c,k=a.metal,h=hp+a.h;
  if(L.nine&&m>0){const b=L.bevel,e=1-ss(0,b*1.7,D[p]),n=surf(L.nine,x,y,e,8.1),q=cl(D[p]/b),hh=44+Math.sqrt(1-(1-q)**2)*b*.95+n.h;c=mx(c,n.c,m);k=mix(k,n.metal,m);h=mix(h,hh,m)}
  if(L.cut){h-=(1-ss(0,L.bevel,DO[p]))*15}
  if(L.spray){const n=surf({...L.plate,...L.spray},x,y,0,2.3),s=m*(1-0);if(s>0){c=mx(c,n.c,s);k=mix(k,n.metal,s);h=mix(h,hp+n.h,s)}else{const mist=ss(.0,.5,ao[p])*(hs(i>>1,j>>1)>.72?.5:.08);c=mx(c,[214,200,172],mist)}}
  H[p]=h;C[p*3]=c[0];C[p*3+1]=c[1];C[p*3+2]=c[2];K[p]=k}
 const out=new OffscreenCanvas(N,N),X=out.getContext('2d'),im=X.createImageData(N,N),o=im.data,l=[-.46,-.66,.6];
 for(let j=0;j<N;j++)for(let i=0;i<N;i++){const p=j*N+i,a=H[j*N+Math.max(0,i-1)],b=H[j*N+Math.min(N-1,i+1)],c=H[Math.max(0,j-1)*N+i],d=H[Math.min(N-1,j+1)*N+i];let nx=(a-b)*.5,ny=(c-d)*.5,nz=1;const q=1/Math.hypot(nx,ny,nz);nx*=q;ny*=q;nz*=q;
  const df=Math.max(0,nx*l[0]+ny*l[1]+nz*l[2]),hx=l[0],hy=l[1],hz=l[2]+1,hl=Math.hypot(hx,hy,hz),sp=Math.max(0,(nx*hx+ny*hy+nz*hz)/hl),k=K[p],x=i/N,y=j/N;
  const sheen=.5+.5*Math.sin((x*.9+y*1.5)*7.4+.5)+.25*Math.sin((x*.9+y*1.5)*19),env=cl(.5-ny*.62-nx*.36+(sheen-.55)*.3*nz),mt=mix(.24,1.42,ss(.05,.98,env));const on=M[p];
  let s=1;if(L.nine){s=mix(1-.72*sh[p]-.3*ao[p],1,on)}const vg=1-.42*ss(.42,.78,Math.hypot(x-.46,y-.42));
  for(let z=0;z<3;z++){let v=C[p*3+z]*mix(.34+1.02*df,mt,k)+255*(Math.pow(sp,60)*.62*k+Math.pow(sp,14)*.07*(1-k));v*=cl(s,.1)*vg;
   if(L.cut){const G=L.glow[z],edge=ss(0,1,on),deep=cl(D[p]/90),wall=j>0&&D[p]<20?1:0,bg=mix(G*1.02+34,G*.62,ss(.1,.95,y*.75+deep*.18))*(1-.62*(1-ss(0,26,D[p]))*ss(.0,.7,1-y*.5));v=mix(v+G*.2*gl[p]*(1-on),bg,edge)}
   o[p*4+z]=cl(v,0,255)}o[p*4+3]=255}
 X.putImageData(im,0,0);return out}
