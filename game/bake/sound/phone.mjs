// how loud music and sounds are as they leave the game, and what a phone speaker leaves of them (it plays little below 500 Hz): node bake/sound/phone.mjs [files]
import fs from 'node:fs';
const D=import.meta.dirname+'/../../sfx/';
const read=f=>{const b=fs.readFileSync(f);let i=12,r=0,c=1,bits=16;for(;i<b.length;){const id=b.toString('latin1',i,i+4),n=b.readUInt32LE(i+4);if(id==='fmt '){c=b.readUInt16LE(i+10);r=b.readUInt32LE(i+12);bits=b.readUInt16LE(i+22)}if(id==='data'){const N=n/2/c|0,x=new Float32Array(N);for(let k=0;k<N;k++){let s=0;for(let q=0;q<c;q++)s+=b.readInt16LE(i+8+(k*c+q)*2);x[k]=s/c/32768}return{x,r,bits}}i+=8+n+(n&1)}};
const hp=(x,r,f)=>{const w=2*Math.PI*f/r,cs=Math.cos(w),al=Math.sin(w)/1.414,a0=1+al,b0=(1+cs)/2/a0,b1=-(1+cs)/a0,a1=-2*cs/a0,a2=(1-al)/a0;let p=0,q=0,u=0,v=0;return x.map(s=>{const y=b0*s+b1*p+b0*q-a1*u-a2*v;q=p;p=s;v=u;u=y;return y})};
const db=x=>{let s=0;for(const v of x)s+=v*v;return (10*Math.log10(s/x.length+1e-12)).toFixed(1)};
const top=x=>{let m=0;for(const v of x)m=Math.max(m,Math.abs(v));return (20*Math.log10(m+1e-9)).toFixed(1)};
const l=process.argv.slice(2);const fsx=l.length?l:[...fs.readdirSync(D+'music').filter(f=>f.endsWith('.wav')).map(f=>'music/'+f),'shotgun.wav','smg.wav','hit.wav','hurt.wav','won.wav'];
for(const f of fsx){if(!fs.existsSync(D+f))continue;const{x,r}=read(D+f);const y=hp(hp(x,r,500),r,350);console.log(f.padEnd(26),'rms',db(x),'peak',top(x),' phone rms',db(y),'peak',top(y))}
