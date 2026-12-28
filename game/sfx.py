"""python3 sfx.py -> writes the sound effects and the music loop into sfx/ (all generated, no samples)."""
import math,random,struct,wave,os
os.chdir(os.path.dirname(os.path.abspath(__file__))); R=22050; rn=random.Random(1)
def save(n,s,g=.8):
    m=max(1e-6,max(map(abs,s))); w=wave.open(f'sfx/{n}.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes(b''.join(struct.pack('<h',int(v/m*g*32000)) for v in s)); w.close()
def mk(sec,f): return [f(i/R) for i in range(int(R*sec))]
def lp(s,a):
    y=0; o=[]
    for v in s: y+=a*(v-y); o.append(y)
    return o
nz=lambda: rn.uniform(-1,1); ex=math.exp; sn=lambda f,t: math.sin(2*math.pi*f*t)
add=lambda *a:[sum(v) for v in zip(*a)]
save('shotgun',add(lp(mk(.34,lambda t:nz()*ex(-t*17)),.45),mk(.34,lambda t:.9*sn(120*ex(-t*9),t)*ex(-t*13))),.75)
save('launch',add(lp(mk(.3,lambda t:nz()*ex(-t*9)*min(1,t*60)),.2),mk(.3,lambda t:.4*sn(190-300*t,t)*ex(-t*11))),.6)
save('boom',add(lp(mk(.75,lambda t:nz()*ex(-t*6)),.13),mk(.75,lambda t:.5*sn(62*ex(-t*2.2),t)*ex(-t*5))),.9)
save('snap',mk(.16,lambda t:nz()*ex(-t*70)+.8*sn(1900,t)*ex(-t*55)+.5*sn(2740,t)*ex(-t*40)),.7)
save('set',mk(.12,lambda t:.6*nz()*ex(-t*90)+sn(420,t)*ex(-t*45)),.5)
save('dash',lp(mk(.2,lambda t:nz()*math.sin(math.pi*t/.2)),.3),.4)
save('squeak',mk(.13,lambda t:sn(1500+900*math.sin(t*38),t)*ex(-t*24)+.3*nz()*ex(-t*60)),.35)
save('hurt',mk(.2,lambda t:(sn(210-420*t,t)+.4*nz())*ex(-t*15)),.6)
save('clang',mk(.22,lambda t:(sn(870,t)+.7*sn(1310,t)+.5*sn(2230,t))*ex(-t*24)),.4)
save('pick',mk(.12,lambda t:sn(760 if t<.045 else 1140,t)*ex(-t*18)),.3)
save('click',mk(.06,lambda t:(sn(620,t)+.5*nz())*ex(-t*80)),.45)
save('reload',mk(.24,lambda t:nz()*(ex(-t*90)+(ex(-(t-.13)*80) if t>.13 else 0))+.4*sn(300,t)*ex(-t*40)),.4)
save('swing',lp(mk(.45,lambda t:nz()*math.sin(math.pi*t/.45)**2),.08),.6)
save('horn',mk(.9,lambda t:sum(sn(f,t)/(i+1) for i,f in enumerate((196,294,392,588)))*min(1,t*12)*ex(-t*2.6)),.45)
save('win',mk(1.3,lambda t:sum(sn(f,t-k*.14)*ex(-(t-k*.14)*4) for k,f in enumerate((294,370,440,587)) if t>k*.14)),.5)
save('shoot',mk(.1,lambda t:(nz()*.8+sn(340-1500*t,t))*ex(-t*38)),.3)
B=60/112; N=int(R*B*32); s=[0]*N
def put(t0,sec,f,g):
    a=int(t0*R)
    for i in range(int(sec*R)): s[(a+i)%N]+=g*f(i/R)
for b in range(32):
    if b%4 in(0,) or b%8==6: put(b*B,.3,lambda t:sn(95*ex(-t*16)+38,t)*ex(-t*11),1)
    if b%4==2: put(b*B,.18,lambda t:nz()*ex(-t*22),.32)
    for h in(0,.5): put((b+h)*B,.05,lambda t:nz()*ex(-t*110),.12 if h else .07)
roots=[73.4,73.4,87.3,65.4]
for bar in range(8):
    r=roots[bar//2]
    for k,m in((0,1),(1.5,1),(2,1.5),(3,1),(3.5,1.2)): put((bar*4+k)*B,.4,lambda t,f=r*m:(sn(f,t)+.45*sn(2*f,t)+.2*sn(3*f,t))*ex(-t*5),.42)
    for m in(4,4.8,6): put(bar*4*B,B*3.8,lambda t,f=r*m:sn(f,t)*sn(.13,t+.4)*min(1,t*2)*ex(-t*.7),.045)
save('music',lp(s,.6),.6); print('ok',len(os.listdir('sfx')))
