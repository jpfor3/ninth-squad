"""python3 sfx_more.py -> element, spell and reaction sounds in sfx/ (generated, no samples)."""
import math,random,struct,wave,os
os.chdir(os.path.dirname(os.path.abspath(__file__))); R=22050; rn=random.Random(2)
def save(n,s,g=.6):
    m=max(1e-6,max(map(abs,s))); w=wave.open(f'sfx/{n}.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes(b''.join(struct.pack('<h',int(v/m*g*32000)) for v in s)); w.close()
def mk(sec,f): return [f(i/R)*min(1,(sec-i/R)*40) for i in range(int(R*sec))]
def lp(s,a):
    y=0; o=[]
    for v in s: y+=a*(v-y); o.append(y)
    return o
nz=lambda: rn.uniform(-1,1); ex=math.exp; sn=lambda f,t: math.sin(2*math.pi*f*t)
add=lambda *a:[sum(v) for v in zip(*a)]
save('el_fire',add(lp(mk(.6,lambda t:nz()*min(1,t*25)*ex(-t*5)),.16),mk(.6,lambda t:.12*nz()*(rn.random()<.04)*ex(-t*3))),.7)
save('el_frost',mk(.4,lambda t:sum(sn(f,t)*ex(-t*d) for f,d in((2093,14),(2794,18),(3951,24)))+.5*nz()*ex(-t*45)),.4)
save('el_storm',mk(.35,lambda t:nz()*(rn.random()<.35)*ex(-t*9)+.5*(1 if sn(95+60*sn(31,t),t)>0 else -1)*ex(-t*13)),.5)
save('el_venom',lp(mk(.5,lambda t:sn(180+130*abs(sn(7,t)),t)*ex(-t*6)+.35*nz()*ex(-t*8)),.35),.55)
save('el_gravity',mk(.7,lambda t:(sn(70-28*t,t)+.4*sn(141-50*t,t)*sn(6,t))*math.sin(math.pi*min(1,t/.7))**.6),.7)
save('el_light',mk(.7,lambda t:sum(sn(f,t)/(i+1) for i,f in enumerate((880,1320,1760,2640)))*min(1,t*30)*ex(-t*5)),.4)
save('react',add(mk(.45,lambda t:(sn(330+500*t,t)+.6*sn(495+750*t,t))*ex(-t*7)),lp(mk(.45,lambda t:nz()*ex(-t*12)),.3)),.55)
save('throw',lp(mk(.25,lambda t:nz()*math.sin(math.pi*t/.25)**2),.22),.4)
print('ok')
