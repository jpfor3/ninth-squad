"""python3 art/chars.py -> writes art/heroes.json and art/bosses.json (SVG fragments, viewBox 0 0 160 160).
Drawing is stateful: helpers append to OUT, and T() moves, scales or mirrors everything drawn inside it.
Positions are baked in, so the light always comes from the upper right, also on mirrored parts."""
import math,re,json,os
from contextlib import contextmanager
os.chdir(os.path.dirname(os.path.abspath(__file__)))
K='#10171a'; OUT=[]; MAT=[(1,0,0,1,0,0)]
# ---------- core
def mix(a,b,t): return '#'+''.join(f'{round(int(a[i:i+2],16)*(1-t)+int(b[i:i+2],16)*t):02x}' for i in(1,3,5))
def dark(c,t=.36): return mix(c,'#12131f',t)
def lite(c,t=.26): return mix(c,'#fff0d2',t)
def n1(v): s=f'{v:.1f}'; s=s[:-2] if s.endswith('.0') else s; s='0' if s=='-0' else s; return s.replace('0.','.',1) if s.startswith(('0.','-0.')) else s
@contextmanager
def T(x=0,y=0,s=1,rot=0,fx=1,sy=1):
    a,b,c,d,e,f=MAT[-1]; r=math.radians(rot); A,B,C,D=math.cos(r)*s*fx,math.sin(r)*s*fx,-math.sin(r)*s*sy,math.cos(r)*s*sy
    MAT.append((a*A+c*B,b*A+d*B,a*C+c*D,b*C+d*D,a*x+c*y+e,b*x+d*y+f))
    try: yield
    finally: MAT.pop()
def ap(p): a,b,c,d,e,f=MAT[-1]; return a*p[0]+c*p[1]+e,b*p[0]+d*p[1]+f
def sc(): a,b,c,d,_,_=MAT[-1]; return math.sqrt(abs(a*d-b*c))
def parse(d):
    r=[]; x=y=0
    for c,a in re.findall(r'([MLQCHVZ])([^MLQCHVZ]*)',d):
        v=[float(q) for q in re.findall(r'-?\d*\.?\d+',a)]
        if c=='Z': r.append(('Z',[])); continue
        if c in'HV':
            for q in v: x,y=(q,y) if c=='H' else (x,q); r.append(('L',[ap((x,y))]))
            continue
        k={'M':1,'L':1,'Q':2,'C':3}[c]; pts=list(zip(v[::2],v[1::2]))
        for i in range(0,len(pts),k): r.append((c if not(c=='M' and i) else 'L',[ap(q) for q in pts[i:i+k]])); x,y=pts[i+k-1]
    return r
def emit(cm):
    o='';cx=cy=sx=sy=0;last=''
    for c,p in cm:
        if c=='Z': o+='Z'; cx,cy=sx,sy; last='Z'; continue
        p=[(round(a,1),round(b,1)) for a,b in p]
        if c=='M': o+=f'M{n1(p[0][0])} {n1(p[0][1])}'; sx,sy=p[0]; last=''
        else:
            t=' '.join(f'{n1(a-cx)} {n1(b-cy)}' for a,b in p); t=t.replace(' -','-'); l=c.lower()
            o+=(l if l!=last else('' if t[0]=='-' else ' '))+t; last=l
        cx,cy=p[-1]
    return o
def flat(cm,n=4):
    r=[];q=None
    for c,p in cm:
        if c in'ML': r.append(p[0])
        elif c=='Q': r+=[tuple((1-t)**2*q[i]+2*t*(1-t)*p[0][i]+t*t*p[1][i] for i in(0,1)) for t in(j/n for j in range(1,n+1))]
        elif c=='C': r+=[tuple((1-t)**3*q[i]+3*t*(1-t)**2*p[0][i]+3*t*t*(1-t)*p[1][i]+t**3*p[2][i] for i in(0,1)) for t in(j/n for j in range(1,n+1))]
        if p: q=p[-1]
    o=[]
    for a in r:
        if not o or math.dist(a,o[-1])>.6: o.append(a)
    if len(o)>2 and math.dist(o[0],o[-1])<.6: o.pop()
    return o
def rdp(p,e=.55):
    if len(p)<3: return p
    (ax,ay),(bx,by)=p[0],p[-1]; L=math.dist(p[0],p[-1]) or 1e-6
    m,i=max((abs((bx-ax)*(ay-q[1])-(ax-q[0])*(by-ay))/L,j) for j,q in enumerate(p[1:-1],1))
    return [p[0],p[-1]] if m<e else rdp(p[:i+1],e)[:-1]+rdp(p[i:],e)
def raw(cm,f,st=None,w=0,op=1):
    # the wrapping group in frag() sets fill none and stroke-width 2.8, so those are left out here
    a=(f' fill="{f}"' if f!='none' else '')+(f' stroke="{st}"'+(f' stroke-width="{n1(w)}"' if n1(w)!='2.8' else '') if st else '')+(f' opacity="{n1(op)}"' if op<1 else '')+'/>'
    if OUT and op==1 and OUT[-1].startswith('<path') and OUT[-1].split('"',2)[2]==a and (f=='none' or not st): OUT[-1]=OUT[-1].split('"',2)[0]+'"'+OUT[-1].split('"',2)[1]+emit(cm)+'"'+a
    else: OUT.append(f'<path d="{emit(cm)}"'+a)
def p(d,f,op=1): raw(parse(d),f,op=op)
def s(d,c,w,op=1): raw(parse(d),'none',c,max(.7,w*sc()),op)
def strip(pts,dr,t,inset):
    """Crescent along the edges that face direction dr: the cel shade and the rim light."""
    n=len(pts)
    if n<3: return
    ar=sum(pts[i][0]*pts[(i+1)%n][1]-pts[(i+1)%n][0]*pts[i][1] for i in range(n)); g=1 if ar>0 else -1; N=[]
    for i in range(n):
        a,b,c=pts[i-1],pts[i],pts[(i+1)%n]; u=[]
        for q,r in((a,b),(b,c)): L=math.dist(q,r) or 1; u.append(((r[1]-q[1])/L*g,-(r[0]-q[0])/L*g))
        x,y=u[0][0]+u[1][0],u[0][1]+u[1][1]; L=math.hypot(x,y) or 1; x/=L;y/=L; N.append((x,y,min(1.6,1/max(.4,x*u[0][0]+y*u[0][1]))))
    D=[max(0,x*dr[0]+y*dr[1]) for x,y,_ in N]; D=[0 if v<.12 else t*v**.8 for v in D]
    z=next((i for i in range(n) if D[i]==0),None)
    if z is None: return
    run=[]
    for j in range(z,z+n+1):
        i=j%n
        if D[i]>0: run.append(i)
        elif run:
            k=[(run[0]-1)%n]+run+[i]
            q=lambda e:[(pts[m][0]-N[m][0]*e(m)*N[m][2],pts[m][1]-N[m][1]*e(m)*N[m][2]) for m in k]
            if sum(math.dist(pts[k[h]],pts[k[h+1]]) for h in range(len(k)-1))>5: yield rdp(q(lambda m:inset))+rdp(q(lambda m:inset+D[m]))[::-1]
            run=[]
def b(d,c,t=4,lw=2.8,dk=None,lt=None,hi=None,cm=None):
    """Big shape: outline, base, shadow on the lower left, light on the upper right."""
    cm=cm or parse(d); raw(cm,c,K,lw); shade(flat(cm),c,t,lw,dk,lt,hi)
def shade(f,c,t,lw,dk,lt,hi):
    if t:
        for q in strip(f,(-.77,.64),t,lw/2-.2): raw([('M',[q[0]])]+[('L',[a]) for a in q[1:]]+[('Z',[])],dk or dark(c))
        h=(t*.42 if t>=2 else 0) if hi is None else hi
        if h:
            for q in strip(f,(.7,-.71),h,lw/2-.1): raw([('M',[q[0]])]+[('L',[a]) for a in q[1:]]+[('Z',[])],lt or lite(c))
def el(x,y,a,bb=None,rot=0):
    bb=bb or a; r=math.radians(rot); k=.552; q=lambda u,v:(x+u*a*math.cos(r)-v*bb*math.sin(r),y+u*a*math.sin(r)+v*bb*math.cos(r)); f=lambda *v:' '.join(f'{c:.2f}' for w in v for c in q(*w))
    return f'M{f((1,0))}C{f((1,k),(k,1),(0,1))}C{f((-k,1),(-1,k),(-1,0))}C{f((-1,-k),(-k,-1),(0,-1))}C{f((k,-1),(1,-k),(1,0))}Z'
def e(x,y,a,bb=None,f=K,rot=0,st=None,w=0,op=1):
    bb=bb or a; m=MAT[-1]
    if rot or abs(m[1])>.01 and abs(a-bb)>.2: raw(parse(el(x,y,a,bb,rot)),f,st,w*sc(),op)
    else:
        q=ap((x,y)); S=sc(); OUT.append((f'<circle cx="{n1(q[0])}" cy="{n1(q[1])}" r="{n1(a*S)}"' if abs(a-bb)<.05 else f'<ellipse cx="{n1(q[0])}" cy="{n1(q[1])}" rx="{n1(a*S)}" ry="{n1(bb*S)}"')+f' fill="{f}"'+(f' stroke="{st}" stroke-width="{n1(w*S)}"' if st else '')+(f' opacity="{n1(op)}"' if op<1 else '')+'/>')
def be(x,y,a,bb=None,c=K,t=4,rot=0,lw=2.8,dk=None,lt=None,hi=None):
    e(x,y,a,bb,c,rot,K,lw/sc()); shade(flat(parse(el(x,y,a,bb,rot)),3),c,t,lw,dk,lt,hi)
def norm(P):
    r=[]
    for i in range(len(P)):
        a,c=P[max(0,i-1)],P[min(len(P)-1,i+1)]; L=math.dist(a[:2],c[:2]) or 1; r.append((-(c[1]-a[1])/L,(c[0]-a[0])/L))
    return r
def limb(P,c,t=4,soft=False,cap=False,**k):
    """Tapered limb through (x, y, width) points. soft: smooth curve instead of joints."""
    N=norm(P); A=[(q[0]+n[0]*q[2]/2,q[1]+n[1]*q[2]/2) for q,n in zip(P,N)]; B=[(q[0]-n[0]*q[2]/2,q[1]-n[1]*q[2]/2) for q,n in zip(P,N)][::-1]
    def side(S):
        if not soft or len(S)<3: return ''.join(f'L{x:.2f} {y:.2f}' for x,y in S)
        o=f'L{S[0][0]:.2f} {S[0][1]:.2f}'
        for i in range(1,len(S)-1):
            u=S[i+1] if i==len(S)-2 else ((S[i][0]+S[i+1][0])/2,(S[i][1]+S[i+1][1])/2); o+=f'Q{S[i][0]:.2f} {S[i][1]:.2f} {u[0]:.2f} {u[1]:.2f}'
        return o
    end=''
    if cap: (x,y,w),(u,v,_)=P[0],P[1]; L=math.dist((x,y),(u,v)); dx,dy=(x-u)/L*w*.62,(y-v)/L*w*.62; end=f'C{B[-1][0]+dx:.2f} {B[-1][1]+dy:.2f} {A[0][0]+dx:.2f} {A[0][1]+dy:.2f} {A[0][0]:.2f} {A[0][1]:.2f}'
    b('M'+side(A)[1:]+side(B)+end+'Z',c,t,**k)
def bez(P,t):
    """Point on the soft limb centre line, for rings and links."""
    n=len(P)-2; i=min(n-1,int(t*n)); u=t*n-i; a=P[0] if i==0 else tuple((P[i][j]+P[i+1][j])/2 for j in range(3)); c=P[-1] if i==n-1 else tuple((P[i+1][j]+P[i+2][j])/2 for j in range(3)); m=P[i+1]
    q=tuple((1-u)**2*a[j]+2*u*(1-u)*m[j]+u*u*c[j] for j in range(3)); dx,dy=(2*(1-u)*(m[j]-a[j])+2*u*(c[j]-m[j]) for j in(0,1)); return q+(math.atan2(dy,dx),)
def tail(P,c,rings=(),rc=None,tip=None,t=3):
    limb(P,c,t,True)
    for r in rings:
        x,y,w,a=bez(P,r); w=w/2-2.3; u,v=-math.sin(a)*w,math.cos(a)*w; s(f'M{x+u:.1f} {y+v:.1f}L{x-u:.1f} {y-v:.1f}',rc,3)
def bolt(*q,c='#c3cbc8'):
    for x,y in q: e(x,y,1.1,f=c)
# ---------- cats
FUR={'rook':('#7d7f80','#45494b','#a3a5a3','#e0dacd','#ffb52e'),'ash':('#e2ddd2','#a29d94','#fffaf0','#fffaf0','#6fd0ff'),'boulder':('#b8622f','#6b3018','#da8a4c','#f0d7b8','#ffd35a'),
'vesper':('#3f424c','#1d1f26','#646875','#7b7e8a','#9be36a'),'sable':('#ddc9a6','#a08868','#f3e6cb','#6b4a38','#6fc4ff'),'flint':('#c8743a','#7a3d1e','#e59a5c','#efe4d2','#ffcf4a'),
'sonjimon':('#b3a7b4','#74677a','#d6ccd6','#f4ebe8','#6fdcc0')}
SKULL='M-29 -4Q-29 -17 -18 -23Q-6 -28 8 -27Q23 -25 27 -12L29 0L28 10Q23 21 10 23Q-8 24 -19 19L-32 16L-28 10L-35 4L-29 0Z'
EAR_N='M-29 -5L-31 -37Q-14 -34 -3 -24Z'; EAR_T='M-29 -5L-32 -22L-26 -25L-30 -37Q-21 -36 -16 -32L-17 -26L-10 -29L-3 -24Z'; EAR_F='M8 -25Q15 -34 27 -37L28 -8Z'
def ears(F,near=EAR_N,c=None,inner='#9c5a50'):
    f,dk,lt,_,_=F; c=c or f; b(EAR_F,c,3); p('M14 -24Q18 -29 24 -31L24.500 -15Z',inner); b(near,c,3.5)
    p('M-25 -13L-26.500 -30Q-17 -27 -10 -22Z' if near!=EAR_T else 'M-25 -12L-27 -20L-21 -24L-20 -27L-19 -23L-11 -23Z',inner); s('M-23 -15L-21 -23',lt if c==f else lite(c),1.6)
def face(F,marks=lambda:None,muz=True,skull=True):
    f,dk,lt,mz,eye=F
    if skull: b(SKULL,f,5,dk=dk,lt=lt)
    marks()
    p('M-20 -13L3 -6L6 1L-3 2L-18 -7ZM28 -13L17 -6L14 1L22 1L28 -6Z',dk)
    if muz:
        p('M-2 11Q3 4 13 3Q23 4 26.500 9Q25 19 12 21.500Q1 20 -2 11Z',mz); p('M-2 11Q-1 20 12 21.500Q17 21 20 19Q8 19 2 9Z',mix(mz,dk,.45))
        p('M9.500 3.500Q14 2.500 18.500 3.500L15 8Z','#4a2422'); s('M15 7V11M7.500 16Q9.500 12 15 11Q19.500 12 21.500 15.500',K,1.5)
        e(5,11,.7,f=dk); e(3.5,14,.7,f=dk); e(23,11.5,.6,f=dk)
    p('M-16.500 -8L4 -.5Q2 6 -5 6Q-13.500 4 -16.500 -8ZM27.500 -7L16.500 -.5Q17 5 21 5Q26 3 27.500 -7Z',eye); p('M-16.500 -8L4 -.5L3 2Q-8 -1 -15 -4ZM27.500 -7L16.500 -.5L17 2Q23 0 27 -4Z',dark(eye,.5))
    e(-4.2,1.6,1.5,3.6); e(21.6,.9,1.2,3.2); e(-2.6,.2,.9,f='#fff'); e(22.6,-.4,.7,f='#fff')
    s('M-18 -9L5 -.8M28 -8.500L16 -.8',K,2.8); s('M-13.500 5Q-9 8 -4 7.500',K,1.2)
    if muz: s('M-3 12L-18 9M-3 15L-17 17M26 10L37 7M25.500 13.500L37 15',lite(mz,.6),.9)
def stripes(c):
    p('M-1 -26L2 -26L3 -14L1 -11ZM6 -26.500L10 -26.500L10 -13L7.500 -10ZM14 -25L18 -24L15.500 -13L13.500 -12Z',c); p('M-28 3L-19 5L-28 7ZM-27 11L-17 11L-25 15Z',c)
def paw(x,y,F,r=1,rot=0,c=None):
    with T(x,y,r,rot): b('M-6 -4Q-5 -7 1 -7Q7 -6.500 7.500 0Q7 6 1 6.500Q-6 7 -6.500 1Z',c or F[0],3,2.5,dk=c and dark(c) or F[1]); s('M3 -2.500L7 -2.500M3 1L7.500 1',c and dark(c,.6) or F[1],1.3)
def arm(P,c,F,cuff=None,r=1,rot=0,glove=None,hand=True):
    limb(P,c,4.5,cap=True); (ax,ay,_),(x,y,w)=P[-2],P[-1]; L=math.dist((ax,ay),(x,y)); u,v=(x-ax)/L,(y-ay)/L
    s(f'M{x-ax and P[1][0]-3:.1f} {P[1][1]-2}L{P[1][0]+2.5:.1f} {P[1][1]-3.5}',dark(c),1.2)
    if cuff: limb([(x-u*5,y-v*5,w+2.5),(x+u*.5,y+v*.5,w+2)],cuff,2,lw=2.4)
    if hand: paw(x+u*5,y+v*5,F,r,rot,glove)
def boot(x,c='#3a3532',y=146,sc_=1,sole='#1b2326'):
    with T(x,y,sc_): b('M-8 -17L7 -18L8 -10Q18 -9 18 -1.500H-9Z',c,3.5); b('M-9.500 -3H18.500V0H-9.500Z',sole,0,2); s('M-1 -13L7 -13.500M0 -10L8 -10',lite(c,.45),1.3); s('M-7 -14V-5',dark(c),2)
def leg(P,c,x,bt='#3a3532',pad=None,bs=1):
    limb(P,c,5); kx,ky,w=P[1]
    s(f'M{kx-w*.3:.1f} {ky-7}L{kx+w*.2:.1f} {ky-9}',dark(c),1.3)
    if pad:
        with T(kx+2,ky): b('M-6 -6L5 -7L7 3L1 8L-6 5Z',pad,3,2.3); s('M-3 0L4 -1',dark(pad),1.3)
    boot(x,bt,sc_=bs)
def pouch(x,y,w,h,c,f=None): b(f'M{x} {y}H{x+w}V{y+h}H{x}Z',c,2,2.2); p(f'M{x+1} {y+1}H{x+w-1}V{y+h*.42:.1f}H{x+1}Z',lite(c,.16)); e(x+w/2,y+h*.45,.9,f=f or '#c9b27a')
# ---------- weapons: grip at 0,0, pointing right
STEEL='#7d898c'; GUNM='#3f4a4e'; WOOD='#7a4c2e'
def shotgun():
    b('M-4 -4L-26 1L-28 12L-20 13L-3 5Z',WOOD,3); s('M-25 4L-26 11',GUNM,2.4); b('M-5 3L3 4L-1 14L-8 12Z',WOOD,2,2.2)
    b('M16 0H54V5H16Z',GUNM,1.5,2.4); b('M14 -6.500H66V-1H14Z',STEEL,1.8,2.4,lt='#c5cfcd'); b('M-6 -7H18V5H-2L-6 4Z','#59666a',2.5); s('M2 -3.500H12',K,2.2)
    b('M22 -2.500H52V8H22Z',WOOD,3,2.4); s('M26 -1V6M29.500 -1V6M46 -1V6',dark(WOOD,.55),1.5); b('M62 -8.500H66V1H62Z',GUNM,0,2)
    for x in(3,7,11): p(f'M{x} .5H{x+2.6}V4H{x}Z','#c8432a')
def smg():
    b('M-8 -4L-24 -5V3L-8 2Z',GUNM,2,2.4); b('M-3 3L5 3L2 15L-6 13Z',GUNM,2,2.4); b('M12 3L20 3L23 20L15 21Z','#59666a',2.5,2.4); s('M16 9L20 8.500M17 14L21 13.500',K,1.2)
    b('M26 -4H42V1H26Z',STEEL,1.5,2.4); b('M-10 -8H24L28 -6V4H-10Z','#59666a',3); p('M-6 -5H6V-2.500H-6Z','#e0902c'); s('M12 -4H24M12 -1H24',K,1.3); b('M4 -13H15V-8H4Z',GUNM,1.5,2.2); e(13.500,-10.5,1.3,f='#ff9a3c'); b('M39 -6H44V3H39Z',GUNM,0,2)
def launcher():
    b('M-74 -13L-60 -9V9L-74 13Z',GUNM,3); b('M-62 -9H52V9H-62Z','#6f7c62',5,lt='#9aa787'); p('M-46 -7.500H-40V7.500H-46ZM34 -7.500H38V7.500H34Z','#d99a2c'); s('M-52 -6V6M28 -6V6',dark('#6f7c62',.6),1.6)
    b('M48 -11H56V11H48Z',GUNM,3); b('M56 -7L66 -6L74 0L66 6L56 7Z','#c8432a',3,2.6); p('M57 -5L65 -4V-1H57Z','#e97a55'); b('M34 -16L46 -17V-9H34Z',GUNM,2,2.3); e(42,-13,2,f='#ffb52e'); b('M37 9H45L42 21H35Z',GUNM,2,2.3)
def railgun():
    b('M-8 -5L-32 -2L-34 11L-26 12L-20 5L-6 4Z',GUNM,3); b('M-4 3L4 4L0 14L-7 12Z',GUNM,2,2.2); s('M20 -1H98',K,6); s('M22 -1H98','#7ff5e6',3.6); s('M24 -1H97','#f0fffb',1.2)
    b('M18 -9H98L104 -4H18Z','#aab5b6',1.6,2.4); b('M18 2H104L98 7H18Z','#6f7d82',1.6,2.4)
    for x in(40,70): b(f'M{x} -10H{x+4}V8H{x}Z',GUNM,0,2)
    b('M-10 -8L20 -10V8H4L-10 5Z','#59666a',3); p('M-4 -4H8V-1H-4Z','#7ff5e6'); b('M-6 -17H20L24 -19V-11L20 -13H-6Z',GUNM,2,2.4); e(23,-15,1.2,3,f='#7ff5e6'); s('M0 -12V-9M13 -12V-9',K,2.4)
def sprayer():
    b('M-4 3L4 4L1 14L-7 12Z',GUNM,2,2.2); b('M20 -3H44V2H20Z',STEEL,1.5,2.4); b('M-12 -7H22V5H-12Z','#59666a',3); b('M-2 -16Q8 -19 18 -16V-8H-2Z','#5fae62',3,2.4,lt='#b6f0a0'); p('M2 -14H5V-9H2Z','#d8ffc4')
    b('M42 -5L54 -9V8L42 4Z',GUNM,2.5,2.4); s('M54.500 -6V5','#8dea7c',2); p('M24 -2H28V1H24Z','#8dea7c')
def pistol(c='#59666a'):
    b('M-5 0L4 1L2 14L-7 12Z',WOOD,2.5,2.4); s('M4 3Q9 9 11 3',K,1.8); b('M-7 -8H25V-1L20 1H-5Z',c,2.6,2.6); s('M12 -4.500H21',K,1.4); s('M-4 -6V-3M-1.500 -6V-3',K,1.2); b('M25 -6.500H31V-2.500H25Z',GUNM,0,2); p('M4 -6H9V-3.500H4Z','#ffcf4a')
def wrench():
    b('M-4 -30H4V34Q0 38 -4 34Z',STEEL,2.5,lt='#c5cfcd'); b('M-5 -28L-13 -36L-12 -50L-5 -54V-43L0 -40L5 -43V-54L12 -50L13 -36L5 -28Z',STEEL,3.5,lt='#c5cfcd'); p('M-2.500 4H2.500V26H-2.500Z','#a8402c')
# ---------- heroes
def rook_head():
    F=FUR['rook']; ears(F,EAR_T); face(F,lambda:stripes(F[1])); s('M-12 -18L-9 -9M-5 7L-3 14','#e0b0a4',2); s('M-14 -14L-8 -15.500M-7 11L-1.500 10','#e0b0a4',1.1)
def rook_legs(F,c,bt=True):
    if bt: leg([(94,104,20),(102,122,16),(105,134,13)],c,105,pad='#59666a'); leg([(70,105,22),(60,123,17),(56,134,14)],c,56,pad='#59666a')
    else:
        for q,x in(([(94,104,20),(101,122,15),(104,138,11)],104),([(70,105,21),(61,123,16),(57,138,12)],57)):
            limb(q,c,5)
            with T(x,146): b('M-7 -10L6 -10Q17 -9 17 -2Q16 0 12 0H-8Z',F[0],3,dk=F[1]); s('M9 -4V-1M13 -5V-1',F[1],1.4); s('M-7 -11L6 -11.500',lite(c,.2),2.2)
ROOK_TAIL=[(62,108,11),(40,128,11),(16,124,10),(14,96,9),(24,84,4)]
def rook():
    F=FUR['rook']; J='#80603f'; R='#b5392a'
    tail(ROOK_TAIL,F[0],(.3,.5,.7,.9),F[1])
    b('M62 66Q42 58 30 68Q20 74 6 66Q12 80 26 82L20 90Q38 88 48 78L64 78Z',R,4); s('M54 70Q42 66 32 74',dark(R),1.6)
    rook_legs(F,'#4b4a45'); arm([(98,76,16),(112,94,14),(118,92,12)],J,F,hand=False)
    b('M58 68Q80 60 102 68L107 88L103 113H60L54 92Z','#2f3a3e',5)
    for i in range(4): p(f'M{82+i} {80+i*6}H{98+i}V{84+i*6}H{82+i}Z','#465257')
    b('M58 68Q70 63 82 65L84 86L79 117L54 119L56 96L52 78Z',J,6); b('M97 66L105 70L109 90L106 117L99 115L101 92Z',J,3); s('M77 72L78 92L74 114',dark(J),1.6); s('M58 100L70 101L68 111L56 110',dark(J),1.4)
    b('M60 106L105 106V112L59 113Z','#2b2a28',0,2.2); b('M86 104H95V114H86Z','#b89a55',2,2); s('M64 70L98 104','#2b2a28',5.5)
    for i in range(5): x,y=68+i*6,74+i*6; s(f'M{x+1.5} {y-1.5}L{x-1.5} {y+1.5}','#d0452e',3); s(f'M{x-1.2} {y+1.2}L{x-2} {y+2}','#e2bd5a',3)
    with T(82,103,rot=-13): shotgun()
    paw(119,95,F,1,-15); arm([(62,78,18),(52,99,16),(73,105,12)],J,F,'#5c4129',rot=5)
    b('M50 72Q56 62 70 65L73 80L62 88L48 85Z','#59666a',5); s('M54 76Q61 71 70 73',lite('#59666a'),1.6); bolt((55,82),(67,79))
    b('M56 62Q80 74 106 60L108 70Q84 84 56 74Z',R,4); s('M64 72Q82 78 100 70M72 69Q84 72 96 68',dark(R),1.5)
    with T(80,43):
        rook_head(); b('M-30 -10Q-2 -23 28 -14L28 -20Q-2 -29 -30 -17Z','#2b2a28',0,2.2)
        for x,y in((1,-20),(18,-20.500)): be(x,y,9.5,7.5,'#3a4448',3,lw=2.4); e(x,y,6.8,5.2,'#ff9a3c'); p(f'M{x-6} {y+1}Q{x-5} {y+5} {x+1} {y+5}Q{x-3} {y+3} {x-2} {y-4}Q{x-6} {y-3} {x-6} {y+1}Z','#b9551c'); s(f'M{x+1} {y-2.5}L{x+4} {y-1}','#fff0c8',1.8)
def rook_base():
    F=FUR['rook']; U='#3b4348'
    tail(ROOK_TAIL,F[0],(.3,.5,.7,.9),F[1]); rook_legs(F,U,False)
    limb([(98,75,15),(114,92,12),(126,104,10)],U,4,cap=True); limb([(119,97,11.5),(129,107,10)],F[0],3,dk=F[1]); paw(131,110,F,1,50)
    b('M60 68Q80 60 101 68L104 88L101 112Q82 118 61 112L57 90Z',U,6); s('M87 72Q92 90 88 110M62 96Q74 100 86 98',dark(U),1.5); s('M68 68Q86 78 98 67',lite(U,.2),2); p('M60 104Q82 111 102 104V108Q82 115 61 108Z','#22292d'); 
    limb([(64,75,16),(48,93,14),(36,108,11)],U,5,cap=True); limb([(43,98,13),(34,111,11)],F[0],3.5,dk=F[1]); s('M40 105L35 101',F[1],2.4); paw(32,115,F,1.05,110)
    with T(80,43): rook_head()
def ash():
    F=FUR['ash']; J='#b08250'; D='#4a4138'
    with T(-4,0):
        tail([(58,106,10),(34,110,11),(20,130,11),(8,118,10),(12,100,4)],F[0])
        leg([(92,102,20),(112,114,16),(114,134,12)],D,114,'#4d4a44',pad='#d9822c'); leg([(68,103,22),(52,118,17),(34,133,13)],D,34,'#4d4a44',pad='#d9822c')
        arm([(97,72,15),(112,88,13),(119,84,11)],J,F,hand=False)
    b('M54 68Q76 60 98 66L102 86L95 109L58 111L50 90Z',J,6); b('M84 65L98 67L101 84L95 106L84 106L87 84Z','#363f43',3,2.4); s('M91 68L93 84L89 104','#e0902c',2); s('M62 92L74 94L72 106',dark(J),1.5)
    pouch(59,95,12,12,'#8a6238'); b('M54 105L97 103L96 110L56 113Z','#2b2a28',0,2.2); pouch(74,101,9,12,'#5a4a38'); s('M64 66Q70 84 88 98','#2b2a28',4)
    with T(88,88,rot=-14): smg()
    paw(112,87,F,.95,-20); arm([(59,76,17),(50,96,15),(76,95,11)],J,F,'#7d5730',rot=-10); b('M48 82L62 88L59 94L46 89Z','#e0902c',2,2.2)
    b('M56 62Q78 72 100 60L103 67Q80 80 55 72Z','#e0902c',3)
    with T(76,42,rot=3):
        ears(F,inner='#c98f86'); s('M-25 2Q-28 -31 -2 -31.500Q14 -32 22 -22',K,8); s('M-25 2Q-28 -31 -2 -31.500Q14 -32 22 -22','#3b464a',4.5); s('M-20 -20Q-12 -30 2 -30','#6d7a7e',1.4)
        face(F,lambda:p('M-28 3L-20 5L-28 7Z',F[1])); b('M-29 -9Q-20 -13 -17 -6L-16 6Q-19 13 -28 11Q-34 7 -33 -2Z','#e8862c',4); e(-25,1,4.5,6,'#3b464a'); e(-25,1,2,3,'#ffd08a'); s('M-22 12Q-14 24 2 21',K,3.6); s('M-22 12Q-14 24 2 21','#59666a',1.6); be(4,20,3.4,2.6,'#3b464a',0,lw=1.6)
def boulder():
    F=FUR['boulder']; A='#6f7c62'; D='#4a5040'
    tail([(50,112,13),(28,132,14),(10,126,13),(10,106,11),(20,98,5)],F[0],(.35,.6,.82),F[1])
    leg([(100,106,27),(108,124,22),(108,134,18)],D,107,'#38342f',pad=A,bs=1.2); leg([(66,106,29),(56,124,24),(52,134,19)],D,51,'#38342f',pad=A,bs=1.25)
    with T(80,62,rot=-7): launcher()
    arm([(106,82,20),(124,90,17),(121,77,14)],'#7c4a2c',F,rot=-80,hand=False); paw(119,73,F,1.15,-85)
    b('M46 76Q78 62 112 74L118 94L110 117H52L42 96Z','#4a5444',6); b('M64 76L108 75L112 93L103 109H72L62 94Z',A,6,lt='#a7b494'); s('M68 92L108 90',dark(A,.6),1.8); p('M84 95L98 94L95 105H87Z','#d99a2c'); s('M87 100L95 99',K,1.5); bolt((69,81),(104,80),(76,105),(100,104))
    b('M48 108H113V116H50Z','#2b2a28',0,2.2); pouch(56,107,13,14,'#5d5138'); pouch(72,109,12,12,'#5d5138'); be(96,114,5,6,'#59634a',2,lw=2.2); s('M94 108H99','#d99a2c',2)
    arm([(52,84,23),(35,99,20),(48,108,16)],'#7c4a2c',F,'#3d352c',r=1.35,rot=20)
    b('M34 78Q40 62 62 66L68 82L56 94L32 92Z',A,6,lt='#a7b494'); b('M34 88L57 90L52 100L31 97Z',D,3,2.4); p('M40 78L58 73L60 78L39 84Z','#d99a2c'); bolt((39,88),(58,85))
    b('M48 70Q80 82 114 68L112 76Q82 90 50 80Z','#a3b04a',3)
    with T(82,47,s=1.03):
        face(F,lambda:(p('M-28 3L-17 5L-28 7ZM-27 11L-15 11L-25 15Z',F[1]),p('M-27 -8Q0 -18 28 -9V-14H-28Z',F[1])))
        b('M-33 -6Q-35 -33 -4 -35Q29 -36 31 -9Q2 -20 -33 -6Z','#66735c',6,lt='#97a585'); b('M-35 -4Q0 -20 33 -8L33 -13Q0 -26 -35 -10Z','#4a5444',2,2.4); s('M-24 -11L-25 8L-13 21',K,3.6); s('M-24 -11L-25 8L-13 21','#8a6b48',1.8)
        p('M-6 -33L2 -33.500L4 -21L-3 -21Z','#d99a2c'); s('M10 -30L17 -24M12 -24L15 -30','#c9d0b5',1.3); bolt((-23,-14),(23,-17))
        for q,i,sl in(('M-29 -21L-31 -39Q-18 -37 -10 -30Z','M-26 -24L-27 -34Q-20 -32 -16 -29Z','M-31 -19Q-22 -27 -8 -29'),('M13 -30Q19 -37 27 -38L27 -21Z','M18 -29Q21 -33 24.500 -34L24.500 -25Z','M12 -30Q21 -28 28 -20')): b(q,F[0],3,dk=F[1]); p(i,'#9c5a50'); s(sl,K,3)
def vesper():
    F=FUR['vesper']; C='#3c6a74'; D='#26363c'
    tail([(52,112,10),(28,118,9),(8,136,9),(6,108,9),(24,92,4)],F[0])
    b('M62 100L48 104L22 142L38 137L44 144L58 136H96L100 143L108 134L124 136L104 98Z',dark(C,.45),4)
    leg([(92,104,17),(100,122,13),(102,134,11)],D,102,'#2a2f35'); leg([(72,104,18),(68,122,14),(66,134,12)],D,66,'#2a2f35')
    limb([(95,72,14),(104,80,12),(107,76,10)],C,3)
    b('M60 68Q80 60 99 67L102 84L98 104L108 128L94 126L88 108L80 136L42 139L56 100L55 82Z',C,6,lt='#6fa3a8'); s('M86 72L90 90L87 108',dark(C),2); s('M62 104L54 134M72 106L68 132',dark(C),1.8)
    p('M84 68L97 68L100 84L96 100L89 101L91 86Z','#1e282d'); s('M90 76H97M91 84H98M91 92H96','#7ff5e6',1.4)
    b('M58 98L99 97L98 104L58 106Z','#1d2326',0,2.2); b('M88 96H96V106H88Z','#aab5b6',2,2); pouch(62,97,10,12,'#2a4048','#7ff5e6'); pouch(75,98,9,11,'#2a4048','#7ff5e6'); s('M60 70L92 98','#1d2326',4)
    with T(76,102,rot=-45): railgun()
    paw(103,75,F,.92,-45); arm([(62,75,16),(47,94,14),(67,105,10)],C,F,'#26444c',r=.95,rot=10)
    b('M50 72Q56 62 69 65L70 74L60 82L50 80Z','#2a4048',4); s('M56 74L66 70','#7ff5e6',1.6)
    b('M52 54L62 73L82 80L104 70L108 54Q84 66 52 54Z','#2f5660',4)
    with T(79,42,rot=-3):
        ears(F,inner='#5a4350'); face(F,lambda:p('M-28 -3L-20 1L-29 4Z',F[1]),muz=False)
        b('M-28 5Q-8 9 4 6Q14 0 28 3L28 11Q22 22 9 24Q-10 25 -20 20L-33 17Z','#2f8490',5,lt='#6fc3c4'); s('M12 3.500Q17 10 12 22M-18 10Q-4 14 8 11M24 8L15 11',dark('#2f8490'),1.5); b('M-9 11L2 11.500L3 18L-6 19Z','#26363c',1.5,2); s('M-6 14H1M-5 16.500H1','#7ff5e6',1)
def sable():
    F=FUR['sable']; B='#5a3d30'; V='#dcd8c8'; G='#4f9a58'; F2=(B,'#33211b','#7a5644',B,F[4])
    tail([(56,110,9),(30,120,9),(10,140,9),(5,116,8),(18,104,4)],B)
    b('M24 60Q24 50 38 50Q52 50 52 60V104Q52 112 38 112Q24 112 24 104Z','#5fae62',6,lt='#b6f0a0'); b('M22 66H54V72H22ZM22 94H54V100H22Z',GUNM,2,2.2); b('M33 43H43V51H33Z',GUNM,2,2.2); s('M28 44H48','#c8432a',3.4); p('M36 77H40V81H44V85H40V89H36V85H32V81H36Z','#f4f0e0'); s('M48 58V64','#e4ffd8',2.4)
    leg([(93,104,18),(104,120,14),(108,134,12)],'#5b6257',108,'#4a4038',pad=G); leg([(71,105,20),(64,123,16),(58,134,13)],'#5b6257',58,'#4a4038',pad=G)
    arm([(97,75,14),(112,96,13),(114,104,11)],'#75806a',F2,hand=False)
    b('M58 68Q80 60 100 67L104 88L100 112H61L55 92Z','#75806a',5); b('M59 68Q68 64 76 66L86 74L94 66L101 69L104 88L101 106H60L56 90Z',V,6); s('M89 74L90 105',dark(V,.5),1.8); s('M59 98H101',G,4)
    p('M67 76H72V81H77V86H72V91H67V86H62V81H67Z',G); b('M93 78H101V88H93Z',mix(V,'#8a8678',.4),1.5,2); s('M94.500 80V76M97.500 80V75','#8dea7c',2)
    b('M59 104H102V111H59Z','#2b2a28',0,2.2); pouch(62,104,11,13,'#c9c3ae',G); pouch(76,105,10,12,'#c9c3ae',G); s('M38 45Q56 36 54 62Q50 118 78 116Q92 114 90 104',K,6.5); s('M38 45Q56 36 54 62Q50 118 78 116Q92 114 90 104','#6d7a72',3.4)
    with T(88,103,rot=8): sprayer()
    paw(115,111,F2,.95,0); arm([(61,77,16),(54,98,14),(76,104,11)],'#75806a',F2,G,rot=5)
    b('M52 72Q58 63 70 66L71 77L61 84L51 82Z',V,4); s('M57 78L67 73',G,3)
    b('M56 63Q78 73 102 61L104 68Q80 81 56 73Z',G,3)
    with T(78,43):
        ears(F,c=B,inner='#8a5a50')
        def m(): p('M-20 -8Q-8 -16 6 -19Q20 -18 27 -9L27.500 8Q22 20 10 21.500Q-6 20 -14 10Q-20 2 -20 -8Z','#8a6650'); p('M-14 -6Q-4 -12 8 -14Q20 -13 26 -7L26 8Q22 19 11 20Q-3 18 -9 9Z',B)
        F3=(F[0],'#33211b',F[2],'#7a5644',F[4]); b(SKULL,F[0],5,dk=F[1],lt=F[2]); face(F3,m,skull=False)
def flint():
    F=FUR['flint']; B='#2c2a2c'; J='#5d6a70'; L='#7a5332'
    tail([(60,108,10),(38,124,10),(22,142,10),(6,130,9),(10,112,4)],F[0],(.62,.7,.78),B)
    with T(46,82,rot=-34): wrench()
    leg([(93,104,19),(108,118,15),(112,134,12)],J,112,'#5a4028'); leg([(70,105,21),(56,121,17),(44,134,13)],J,44,'#5a4028',pad=L)
    with T(127,83,rot=-8): pistol()
    arm([(98,75,14),(110,87,13),(118,87,10)],'#a1623a',F,L,r=.95)
    b('M59 68Q80 60 100 67L103 88L100 112H62L56 92Z','#a1623a',5); b('M68 72L98 71L101 90L99 110H66L64 90Z',L,5); s('M69 74L66 65M97 73L98 65',dark(L,.5),4); s('M70 90H100',dark(L),1.6); b('M78 78H93V88H78Z',lite(L,.12),2,2); s('M82 78V73M86 79V71M90 78V74','#c5cfcd',2)
    b('M58 103L103 101L103 109L58 112Z','#3a2a1c',0,2.4); pouch(60,104,12,14,'#8d5f36'); pouch(75,105,11,13,'#8d5f36'); s('M64 104V97M68 104V95','#c5cfcd',2.6); p('M65 92H71V96H65Z','#c8432a'); b('M89 100H97V110H89Z','#e2b04a',2,2)
    with T(97,102,rot=4): pistol()
    arm([(62,77,17),(50,97,15),(84,107,11)],'#a1623a',F,L,rot=0);
    b('M56 62Q78 73 101 60L104 67Q80 81 55 73Z','#d9b23c',3); b('M60 71L74 76L66 90L58 80Z','#d9b23c',3,2.4)
    with T(78,43,rot=-4):
        b(EAR_F,F[0],3); p('M14 -24Q18 -29 24 -31L24.500 -15Z','#9c5a50'); b(EAR_N,B,3.5); p('M-25 -13L-26.500 -30Q-17 -27 -10 -22Z','#7d4a44')
        def m(): p('M-28 -4Q-28 -16 -17 -22L-5 -25L2 -12L-4 -4L-12 -4L-18 8L-27 6L-33 4L-28 0Z',B); p('M14 -25Q22 -23 26 -13L27 -5L20 -8Z',B); p('M4 -10L11 -10L14 4L4 6L-4 12L-12 9L0 4Z',F[3])
        face(F,m); b('M-30 -9Q-2 -22 28 -13L28 -20Q-2 -29 -30 -17Z','#6b4a2c',0,2.2)
        for x,y in((-3,-20.500),(18,-21)): be(x,y,9.5,9.5,'#b08a45',4,lw=2.4); e(x,y,6.3,6.3,'#1f3a34'); s(f'M{x+1} {y-4}Q{x+4} {y-3} {x+4} {y}','#8de0b0',1.8)
HAIR=('#ecc463','#a87428','#ffe9a6')
def lock(d,t=4): b(d,HAIR[0],t,dk=HAIR[1],lt=HAIR[2])
def harpoon():
    b('M-24 -3L-6 -5V6L-22 9Z',WOOD,3,2.4); b('M-3 4L5 5L2 15L-6 13Z',GUNM,2,2.2); b('M-8 -8H22V6H-8Z',GUNM,3.5,2.6); be(5,8,7.5,7,'#d9a441',3,lw=2.2,lt='#ffe08a'); e(5,8,4,st='#7a5410',w=1.2)
    b('M22 -5H46V1H22Z',STEEL,2,2.2); b('M18 -14L24 -14L27 9L21 9Z','#c8432a',2,2.2,lt='#f08a6a'); s('M46 -2H56',K,4); s('M46 -2H56','#c5cfcd',2); b('M55 -8L67 -2L55 4L58 -2Z','#e6ecea',1.5,2)
def calm(F):
    """A relaxed face: heavy eyelids, long lashes, a small smile and a stalk of grass."""
    f,dk,lt,mz,eye=F
    p('M-2 11Q3 4 13 3Q23 4 26.500 9Q25 19 12 21.500Q1 20 -2 11Z',mz); p('M-2 11Q-1 20 12 21.500Q17 21 20 19Q8 19 2 9Z',mix(mz,dk,.45))
    p('M10 3.800Q14 2.800 18 3.800L15 7.800Z','#a8505a'); s('M15 7V10.500M5.500 13Q9 16.500 15 10.500Q19.500 15 23.500 11.500',K,1.6); e(5,10.5,.7,f=dk); e(3.5,13.5,.7,f=dk); e(23.5,8.5,.6,f=dk)
    for x,w in((-6.5,1),(21.8,.62)):
        with T(x,-1.5):
            p(f'M{-10*w} -2Q{-1*w} -9 {9.5*w} -1Q{7*w} 7.500 {-1*w} 8Q{-8*w} 6.500 {-10*w} -2Z',eye); e(1.2*w,2.6,3.1*w,4.6); e(2.6*w,2.2,1.1*w,f='#fff')
            p(f'M{-10.5*w} -2.500Q{-1*w} -10 {10*w} -1.500L{9.5*w} 1.200Q{-1*w} -2 {-9.6*w} 1.200Z',mix(f,dk,.45)); s(f'M{-10.8*w} 1.200Q{-1*w} -2 {10*w} 1.400',K,2.4)
            s('M-10 1L-14.500 -1.500M-9 1.500L-13 3' if w==1 else 'M6 .8L9.500 -1.800M5.500 1.500L8.500 2.500',K,1.6)
    s('M-3 12L-17 10M-3 15L-16 18M26 9.500L36 7M25.500 13L36 15',lite(mz,.6),.9)
    s('M20 14Q30 14 38 6',K,3.4); s('M20 14Q30 14 38 6','#9fd05a',1.8); p('M36 8Q36 0 43 -2Q43 6 36 8Z','#c6e27a')
def sonjimon():
    F=FUR['sonjimon']; H='#4a6fa5'; D='#3b3f4c'
    tail([(56,110,10),(34,124,11),(12,128,11),(6,106,10),(20,92,4)],F[0],(.62,.78),F[1])
    lock('M54 30Q36 44 38 66Q38 84 26 98Q36 100 42 95Q38 108 30 114Q46 114 54 102L56 112Q74 100 76 72L84 40Z',6)
    s('M52 48Q46 68 46 82Q44 96 38 108M62 56Q58 78 52 98',HAIR[1],1.8); s('M46 56Q44 70 42 80',HAIR[2],1.8)
    leg([(93,104,18),(103,121,14),(106,134,12)],D,106,'#7a5a44'); leg([(71,105,20),(62,122,15),(58,134,13)],D,58,'#7a5a44')
    limb([(97,75,14),(112,88,13),(119,88,11)],H,4,cap=True)
    b('M60 68Q80 60 99 67L101 84L98 98L102 112Q80 118 58 112L62 96L56 84Z','#f0e6d6',5); s('M66 84H98M64 92H97',mix('#f0e6d6','#4a6fa5',.55),2.2)
    b('M60 68Q70 63 80 65L80 84L75 116L55 115L60 96L53 80Z',H,5,lt='#8fb2dc'); b('M95 66L101 69L104 88L105 114L97 114L98 92Z',H,3,lt='#8fb2dc'); s('M76 70L77 86L72 112',dark(H),1.6); s('M60 104L70 105',dark(H),1.5)
    s('M74 100Q86 106 100 101',K,5.5); s('M74 100Q86 106 100 101','#c98a4a',3); be(88,103.500,3.6,3.6,'#d9b45a',1.5,lw=1.8)
    with T(92,97,rot=-10): harpoon()
    paw(117,91,F,.92,-15); arm([(61,76,16),(50,96,15),(82,101,11)],H,F,'#e8dcc8',r=.95,rot=0)
    b('M58 62Q80 72 100 61L102 67Q80 79 57 71Z','#e58a6a',3,lt='#ffc0a0')
    with T(79,43,rot=-3):
        lock('M-18 -24Q-36 -12 -32 12Q-32 28 -40 38Q-24 38 -18 22Z',4)
        ears(F,inner='#d89aa0'); b(SKULL,F[0],5,dk=F[1],lt=F[2]); calm(F)
        lock('M20 -24Q6 -34 -10 -28Q-32 -20 -31 4Q-32 20 -40 32Q-46 44 -34 56Q-34 48 -26 42Q-14 30 -19 12Q-20 0 -8 -8Q6 -13 13 -21Q17 -13 28 -8Q29 -18 20 -24Z',5)
        s('M8 -26Q-14 -22 -22 -4Q-26 10 -26 22Q-28 34 -34 42M14 -23Q0 -20 -12 -12',HAIR[1],1.6); s('M-4 -27Q-22 -20 -27 -2',HAIR[2],2.2)
        b('M-30 -8L-31 -37Q-14 -34 -4 -26Q-22 -22 -30 -8Z',F[0],3,dk=F[1],lt=F[2]); p('M-27 -17L-27.500 -31Q-18 -30 -11 -26Q-22 -23 -27 -17Z','#d89aa0')
# ---------- rats
RF=('#6a5f58','#3c3633','#978a7f'); SKIN='#a3746a'
def rhead(F=RF,eye='#ff5a2a',opn=False,ear=True,big=True):
    """Facing left, nose tip near -48,2. opn: snarling."""
    f,dk,lt=F
    if ear: be(-4,-21,8,10,mix(f,dk,.4),0,rot=-14); e(-4.5,-20,4.5,6.5,dark(SKIN,.3),rot=-14)
    if opn:
        b('M4 8L-14 14L-36 19Q-39 25 -32 27Q-12 32 8 22Z',mix(f,dk,.3),3); p('M-40 8L-8 7L0 18L-14 21L-34 20Z','#3a1416'); p('M-32 19Q-20 12 -8 18L-14 21Z','#a8484a'); p('M-36 20L-35 13L-31.500 14L-31 20ZM-26 19L-24.500 15L-22 18.500Z','#efe0b8')
        b('M22 6Q26 -14 8 -21Q-8 -24 -18 -13L-43 -4Q-51 0 -49 7L-40 11L-18 10L-6 14L2 22Q17 22 22 6Z',f,5,dk=dk,lt=lt); p('M-46 8L-45 19L-40.500 18L-40 9.500ZM-39 10L-38 17L-34.500 10.500ZM-30 10.500L-28.500 15L-26 10.500ZM-23 10.500L-21.500 15L-19 10.500Z','#efe0b8')
    else:
        b('M22 6Q26 -14 8 -21Q-8 -24 -18 -13L-43 -2Q-50 2 -47 9L-34 17Q-12 25 4 22Q18 20 22 6Z',f,5,dk=dk,lt=lt); s('M-45 10Q-32 9 -18 14',K,2); b('M-44 10L-42 19L-36.500 18L-37 10.500Z','#efe0b8',0,1.5); s('M-40.500 11V18','#a08a5c',1)
    if big: p('M-20 -13L-42 -3L-30 -2L-14 -4Z',mix(f,lt,.55)); p('M-44 -4Q-51 -4 -50 2Q-47 5 -43 2Z','#c98078'); big and s('M-34 -1L-29 2M-31 -3L-25 0',dk,1.3)
    p('M-24 -9L-4 -7L-3 2L-13 4L-20 -1Z',dk); p('M-21 -6.500L-6 -1.500Q-9 3 -14 2.500Q-19 0 -21 -6.500Z',eye); e(-13,-.6,1.2,2,K); s('M-24 -9L-4 -2',K,2.6); big and s('M-36 6L-54 12M-35 8L-50 19',lt,.9)
    if ear: be(12,-17,11,13,f,3.5 if big else 0,rot=14,dk=dk,lt=lt); e(11,-16,6.8,9,SKIN,rot=14); p('M5 -13Q7 -22 13 -24Q9 -18 9 -8Z',dark(SKIN,.4))
    big and s('M8 2L14 8M4 6L9 12M14 -2L19 3',dk,1.6)
def claw(x,y,F=RF,r=1,rot=0,fx=1,c=None):
    with T(x,y,r,rot,fx):
        b('M-7 -5L-15 -5L-19 -1L-7 0ZM-7 -1L-15 1L-18 5L-6 4ZM-5 4L-11 7L-12 11L-1 6Z','#d9c9a4',0,1.8)
        be(0,0,9.5,8.5,c or F[0],3.5,lw=2.5); s('M-8 -2L-3 -1M-7 3L-2 2',dark(c or F[0],.55),1.4)
def fist(x,y,F=RF,r=1,rot=0,c=None):
    with T(x,y,r,rot): b('M-9 -7Q0 -11 8 -7Q11 0 8 8Q0 10 -8 8Q-12 0 -9 -7Z',c or F[0],4,2.6,dk=F[1]); s('M-9 -3H-3M-10 1H-3M-9 5H-3',F[1],1.6)
def rfoot(x,c=SKIN,r=1,y=150):
    with T(x,y,r): b('M7 -11L-6 -11Q-20 -9 -22 -1L-19 0H9Z',c,3.5); s('M-13 -6L-16 -1M-7 -7L-9 -1',dark(c,.5),1.5)
def chain(P,n,c='#8d999c',glow=None):
    for i in range(n):
        x,y,_,a=bez([q+(0,) for q in P],(i+.5)/n)
        with T(x,y,rot=math.degrees(a)):
            g=glow==i; q=c if not g else '#ff9a3c'
            if g: e(0,0,14,11,'#ff7a2a',op=.3); e(0,0,9,7,'#ffb052',op=.4)
            r=1.35 if g else 1
            if i%2 and not g: s('M-5 0H5',K,6); s('M-5 0H5',q,3)
            else: raw(parse(el(0,0,6*r,3.6*r)),'none',K,6*r); raw(parse(el(0,0,6*r,3.6*r)),'none',q,3*r)
            if g: raw(parse(el(0,0,6*r,3.6*r)),'none','#fff0cc',1.3)
def foreman():
    F=RF; O='#c2622a'
    tail([(128,128,13),(150,146,11),(158,126,8),(146,112,6),(154,98,3)],SKIN,(.3,.42,.54,.66,.78),dark(SKIN))
    limb([(74,120,30),(66,142,22)],'#46505a',4); b('M80 134L54 133Q40 137 40 150H82Z','#4a3a2c',4); b('M54 134Q40 137 40 147H54Z','#8d999c',3,2.2)
    limb([(72,78,28),(34,76,24),(22,42,18)],F[0],5,True,dk=F[1],lt=F[2]); s('M29 58L36 56M31 63L39 60',F[1],1.8)
    b('M58 74Q66 48 100 44Q138 46 146 80Q152 110 138 130Q112 142 80 134Q56 122 54 98Z',F[0],7,dk=F[1],lt=F[2]); p('M60 84Q58 116 80 130Q104 134 112 122Q88 118 84 78Z','#8d7f73')
    b('M92 46Q136 44 146 80Q151 106 142 124L100 130Q92 96 80 68Z',O,7,lt='#ea9150'); b('M58 74Q62 62 70 58L76 84L72 118L62 108L54 98Z',O,4)
    s('M104 60Q118 92 114 127','#e6d25a',7); s('M66 68Q70 92 66 110','#e6d25a',5); s('M84 100L146 92','#e6d25a',7); s('M96 126L93 134L103 129L108 137L114 128L124 133',dark(O),2); p('M126 60L134 64L130 74L124 70Z',dark(O,.6)); s('M122 62L138 73M124 74L136 61','#d8c8a8',1.2)
    b('M58 116Q96 134 144 116L142 128Q98 144 62 128Z','#3a2c20',3); b('M74 120L88 124L86 137L73 133Z','#d9a83c',3,2.2);
    limb([(122,122,34),(122,143,25)],'#46505a',4); b('M140 134L108 133Q92 138 92 150H142Z','#4a3a2c',4); b('M108 134Q92 138 92 147H108Z','#8d999c',3,2.2)
    chain([(21,36),(11,54),(19,76),(27,96)],7,glow=3)
    be(27,120,25,25,'#4d575b',10,lt='#8a979a',hi=5); p('M31 100L38 103L30 116L22 109Z','#3a4246'); s('M12 126L20 132L18 140M38 128L46 124',K,1.6); b('M18 92H36V99H18Z','#59666a',2,2.4); p('M8 112Q26 122 48 108L49 114Q28 128 7 118Z','#d99a2c')
    for x in(13,25,37): p(f'M{x} {116 if x!=25 else 118}L{x+4} {115 if x!=25 else 117}L{x+1} {122 if x!=37 else 119}L{x-3} {122 if x!=37 else 120}Z',K)
    fist(22,31,F,1.3,-10)
    limb([(126,76,34),(154,106,28),(114,110,20)],F[0],7,True,True,dk=F[1],lt=F[2]); s('M128 74L136 71M129 81L139 78M138 98L146 95',F[1],2)
    chain([(136,100),(124,96),(120,118),(130,114)],4); b('M124 100L134 116L128 120L117 104Z','#4a3a2c',3,2.4); fist(109,111,F,1.5,-15)
    with T(90,52,s=1.05,rot=-4):
        rhead(F,opn=True); b('M-24 -13Q-24 -40 4 -41Q29 -40 29 -12Q4 -20 -24 -13Z','#e0b030',7,lt='#ffe07a'); b('M-36 -9Q-20 -20 4 -20Q24 -20 31 -10L31 -6Q4 -16 -24 -7Z','#c8962a',3); b('M-6 -42Q2 -46 10 -42L10 -21Q2 -22 -6 -20Z','#e0b030',3,2.2,lt='#ffe07a'); s('M15 -36L21 -29L17 -26L22 -20',dark('#e0b030',.6),1.6); be(-13,-26,5.5,5.5,'#59666a',2,lw=2.2); e(-14,-26,3,f='#fff0c0'); p('M18 -14L27 -12L26 -9L18 -11Z','#8a6b20')
EGG='#b9e64a'
def egg(x,y,r=1,rot=0,crack=False):
    with T(x,y,r,rot):
        e(0,0,14,17,EGG,op=.2); b('M0 -13Q9 -8 9 3Q8 12 0 12Q-8 12 -9 3Q-9 -8 0 -13Z',EGG,3.5,2.4,dk='#6d8f2c',hi=0); p('M3 -8Q7 -4 7 1L5 -1Z','#f2ffc0'); p('M1 -6Q6 -1 4 5Q0 9 -3 5Q-5 0 1 -6Z','#5a7a26'); e(1.5,1,1.3,f='#ff5a2a')
        if crack: s('M-7 -4L-3 -7L0 -3L4 -8L7 -4',K,1.4)
def pipe(P,w=13,c='#6c6a62',fl=()):
    limb([q+(w,) for q in P],c,4.5,True,lt='#a5a294')
    for t in fl:
        x,y,_,a=bez([q+(w,) for q in P],t)
        with T(x,y,rot=math.degrees(a)): b(f'M-3 {-w/2-2.5}H3V{w/2+2.5}H-3Z',mix(c,'#8a4a2a',.45),2,2.2)
def brood():
    F=('#7a6964','#453736','#a8948a'); B='#b58a82'
    pipe([(150,142),(150,100),(138,66),(150,42)],14,fl=(.45,.8)); pipe([(120,60),(126,30),(140,22),(138,4)],12,'#59605c',(.3,.7)); e(138,4,4,1.6,f=K)
    tail([(136,128,13),(154,120,10),(144,96,8),(154,78,4)],SKIN)
    pipe([(6,142),(40,126),(110,130),(154,140)],16,fl=(.2,.8))
    egg(140,122,1.15,12)
    b('M50 104Q50 62 88 50Q124 42 142 74Q156 104 138 130Q112 146 78 138Q52 130 50 104Z',B,9,lt='#dfb8aa')
    for d in('M74 58Q64 94 80 136','M94 50Q88 94 102 140','M114 50Q116 96 124 135'): s(d,dark(B,.4),2.6)
    for d in('M98 62Q104 74 98 86L104 96','M126 72Q122 84 130 94','M66 92Q72 100 68 112'): s(d,'#8a3f4c',1.5)
    for x,y,r in((87,104,.9),(109,86,1),(112,116,.95)): e(x,y,13*r,15*r,'#8f6a44',op=.7); e(x,y,9*r,11*r,EGG,op=.65); e(x+1,y+1,4*r,6*r,'#5a7a26'); e(x+3*r,y-5*r,2,2.6,f='#f2ffc0')
    b('M64 60Q76 40 100 42Q128 40 140 66L132 62L130 74L120 60L114 70L106 56L98 66L92 54L84 66Z',F[0],4,dk=F[1],lt=F[2])
    for x,y,r in((84,45,-14),(98,40,-4),(113,41,10),(127,49,28)):
        with T(x,y,rot=r): b('M-4 4L-3 -13H4L5 4Z','#6c6a62',2.5,2.4); b('M-5 -17H6V-12H-5Z','#8a5236',1.5,2.2)
    
    limb([(66,76,17),(46,100,14),(26,94,11)],mix(F[0],F[1],.3),4,True)
    b('M46 64Q60 48 80 56Q86 80 76 100Q62 112 50 100Q42 84 46 64Z',F[0],6,dk=F[1],lt=F[2]); p('M50 72Q60 80 56 98Q50 98 47 86Z',B); s('M52 70L46 74M56 78L50 84',F[1],1.6)
    egg(17,88,1.05,-10,True); claw(27,98,F,.85,-10)
    limb([(72,78,20),(66,114,16),(46,114,12)],F[0],5,True,True,dk=F[1],lt=F[2]); s('M70 76L77 74M70 82L77 81',F[1],1.6); claw(43,115,F,1,-8)
    pipe([(154,146),(116,136),(60,148),(30,140)],14,'#7a5a48',(.3,.72)); pipe([(6,132),(16,148),(50,142),(84,148)],12,'#59605c')
    with T(104,140): raw(parse(el(0,0,9)),'none',K,6.5); raw(parse(el(0,0,9)),'none','#b5392a',3.4); s('M-8 0H8M0 -8V8','#b5392a',2.6); e(0,0,2.6,f='#d9a83c')
    egg(14,132,1.1,-8); egg(34,136,1.25,6,True); egg(54,140,.95,14); egg(126,144,.8,-10)
    with T(57,48,s=1.05,rot=5):
        for q in('M-17 -10L-20 -31L-8 -17Z','M-9 -16L-7 -39L4 -18Z','M1 -18L10 -38L14 -18Z'): b(q,'#d9c9a4',3,2.4)
        rhead(F,'#d8ff5a',True); s('M-14 19Q-16 26 -13 30M-24 20V27','#b9e64a',1.8)
def colossus():
    A='#7f7d6c'; Dk='#3a4344'
    def lg(hip,kn,ft,c,w,plate=False):
        limb([hip+(w,),kn+(w*.85,)],c,4); limb([kn+(w*.8,),(ft[0],ft[1]-10,w*.6)],c,4); s(f'M{hip[0]} {hip[1]+3}L{kn[0]} {kn[1]+3}','#8d999c',1.8)
        be(kn[0],kn[1],w*.55,None,GUNM,3); e(kn[0],kn[1],w*.24,f='#aab5b6')
        x,y=ft; b(f'M{x-14} {y}L{x-8} {y-12}H{x+8}L{x+14} {y}Z',GUNM,4); s(f'M{x-6} {y-3}V{y-7}M{x} {y-3}V{y-8}M{x+6} {y-3}V{y-7}',K,1.6)
        if plate: (ax,ay),(cx,cy)=hip,kn; mx,my=(kn[0]*.52+ft[0]*.48),(kn[1]*.52+ft[1]*.48); a=math.degrees(math.atan2(ft[1]-kn[1],ft[0]-kn[0]))-90; hazard(mx,my,a,w)
    def hazard(x,y,a,w):
        with T(x,y,rot=a): b(f'M{-w*.62} -14L{w*.62} -14L{w*.5} 12L0 17L{-w*.5} 12Z',A,4,lt='#b9b69e'); p(f'M{-w*.4} -4L{w*.42} -10V-4L{-w*.4} 2ZM{-w*.36} 6L{w*.4} 0V5L{-w*.3} 10Z','#d99a2c')
    lg((60,72),(30,64),(34,136),Dk,13); lg((112,72),(142,62),(144,134),Dk,13)
    s('M122 34V6M130 36V14',K,5); s('M122 34V6M130 36V14','#59666a',2.4); e(122,6,2.4,f='#ff5a2a')
    b('M118 30H142V46H118Z',GUNM,3); b('M124 22H136V32H124Z','#8a5236',3,2.4)
    b('M38 58L46 30L104 24L132 36L140 60L128 86L104 98H60L40 82Z',A,8,lt='#b9b69e'); p('M104 26L131 37L138 60L118 62L106 46Z','#a7a48e'); p('M40 60L118 63L127 85L104 96H61L42 81Z','#66655a'); s('M40 59L118 63L139 60M118 63L106 46L104 26M118 63L127 86',K,1.8); bolt((112,34),(128,42),(130,56),(114,52),(122,70),(120,80))
    p('M114 66L134 63L131 70L116 74Z','#4c4b42'); s('M118 70L130 67',K,1.4)
    b('M42 56L49 32L94 28L98 54L70 58Z','#22333a',3); p('M46 53L51 35L66 33L56 55Z','#38525a')
    with T(80,48,s=.68): rhead()
    s('M42 56L49 32L94 28L98 54L70 58Z',K,3); s('M42 56L49 32L94 28L98 54L70 58Z','#8d999c',1); s('M70 58L72 30',K,3.4); s('M70 58L72 30','#8d999c',1.4)
    b('M34 58L98 55L104 66L98 72L36 70Z','#4d5552',3,2.4)
    for i in range(7): p(f'M{40+i*9} 60H{44+i*9}L{41+i*9} 68H{37+i*9}Z','#d99a2c')
    e(82,86,25,21,'#ff7a2a',op=.3); b('M64 72H100L106 86L98 102H68L58 86Z',GUNM,3); be(82,87,14,14,'#ff9a3c',5,dk='#d2541c',lt='#ffe07a',lw=2.4); e(82,87,8,f='#ffd27a'); e(82,87,4.2,f='#fff7e0'); s('M66 76L73 81M98 76L91 81M66 98L73 93M97 98L91 93',K,4); s('M66 76L73 81M98 76L91 81M66 98L73 93M97 98L91 93','#aab5b6',1.8)
    lg((66,88),(46,94),(60,150),'#566060',17,True); lg((106,88),(124,92),(110,150),'#566060',17,True)
    hazard(24,96,2,13); hazard(144,94,-2,13)
    be(44,66,13,13,GUNM,4)
    with T(45,64,rot=-10): b('M-30 -9H6V9H-30Z','#6d7469',5,lt='#a3aa97'); s('M-22 -6V6M-15 -6V6',K,1.6); b('M-40 -11H-29V11H-40Z',GUNM,4); e(-39,0,3,8,'#ff7a2a'); e(-39.5,0,1.5,5,'#ffe9b0'); be(4,0,7,7,'#59666a',3,lw=2.4); e(4,0,2.6,f='#c5cfcd')
    with T(60,24): b('M-10 -10H10L14 4H-12Z','#59605c',3); b('M-34 -9H-9V-4H-34Z',STEEL,1.6,2.2); b('M-34 -2H-10V3H-34Z',STEEL,1.6,2.2); e(1,-4,3,f='#ff5a2a')
STORM='#ffe07a'
def zap(P,w=2.2): d='M'+'L'.join(f'{x} {y}' for x,y in P); s(d,STORM,w*3.4,.3); s(d,STORM,w); s(d,'#fffbe6',w*.4)
def pylon(x,h,r=1):
    with T(x,150,r):
        e(0,-h-4,13,f=STORM,op=.2); b('M-13 0L-10 -8H10L13 0Z',GUNM,3); b(f'M-5 -7L-3 {-h}H3L5 -7Z','#59666a',2,2.4)
        q=''.join(f'M{-8+i} {-13-i*(h-14)/4:.1f}Q0 {-9-i*(h-14)/4:.1f} {8-i} {-13-i*(h-14)/4:.1f}' for i in range(4)); s(q,K,7); s(q,'#b8703a',3.4)
        be(0,-h-4,8,7,STORM,4,dk='#d99a2c',lt='#fffbe6'); e(1,-h-5,3,f='#fffdf0')
def baton():
    b('M-3 -4L3 -4L3 14H-3Z','#3b2f3f',1.5,2.3); b('M-6 -8H6V-3H-6Z','#b89a55',1.5,2.2); b('M-2.500 -8L-1.500 -38H1.500L2.500 -8Z',STEEL,1.2,2.2)
    q='M-4 -15H4M-4 -21H4M-4 -27H4'; s(q,K,5.6); s(q,'#c47a40',2.6)
    e(0,-40,12,f=STORM,op=.3); be(0,-40,6,6,STORM,3,dk='#e0a030',lt='#fffbe6',lw=2.3); e(.5,-40.5,2.6,f='#fffdf0')
def conductor():
    F=('#77706f','#403b40','#a49b95'); C='#54405f'; L='#b5392a'
    pylon(144,52); pylon(16,40)
    tail([(96,112,9),(122,122,8),(126,144,7),(108,150,5),(100,146,3)],SKIN)
    b('M84 76L104 78Q118 108 140 118L126 122L132 134L114 130L110 142L98 124L84 118Z',dark(C,.2),5); p('M100 84Q108 108 126 118L110 122L98 112Z',dark(L,.35))
    limb([(92,104,13),(98,124,10),(94,138,8)],'#2e2a33',3); rfoot(96,'#2b2529',.95); limb([(76,104,14),(66,124,11),(66,138,9)],'#38333e',3.5); rfoot(68,'#322b2f',1)
    limb([(94,64,15),(112,82,13),(122,70,10)],C,4,True,lt='#8a6e96')
    b('M66 58Q80 50 98 57L102 78L98 100L112 134L104 131L97 140L90 130L83 132L74 141L63 135L50 140L63 100L62 78Z',C,6,lt='#8a6e96')
    b('M66 60L82 56L82 96L70 98L64 80Z','#d8d2c2',4,2.4); s('M72 66V94',dark('#d8d2c2',.5),1.3); b('M70 58L80 57L78 64L83 72L74 76L68 70L73 64Z',L,2,2.2); b('M82 55L94 57L92 72L86 92L82 98L80 78Z',lite(C,.12),3,2.4); b('M64 60L70 58L69 76L66 92L62 80Z',C,2,2.4)
    for y in(80,87,94): e(89-(y-80)*.2,y,1.6,f='#d9b45a')
    b('M62 94L100 92L99 99L62 101Z','#221c26',0,2.2); b('M74 92H82V102H74Z','#d9b45a',2,2)
    for x in(68,88,94): s(f'M{x} 103V110','#b8703a',3)
    limb([(72,64,15),(44,72,13),(39,54,10)],C,4.5,True,lt='#8a6e96')
    b('M92 56L106 58L108 68L94 70Z','#d9b45a',2.5,2.4); s('M95 70V74M99 70V75M103 69V74','#d9b45a',2)
    b('M60 56L74 55L73 67L58 67Z','#d9b45a',2.5,2.4); s('M61 68V72M65 68V73M69 68V72','#d9b45a',2)
    with T(35,45,rot=-20,s=.85): baton()
    b('M33 55L44 52L46 58L36 61Z','#e4dccb',2,2.3); fist(37,47,F,.8,-20,'#e4dccb')
    with T(126,62,rot=38,s=.85): baton()
    b('M113 68L123 74L120 80L110 74Z','#e4dccb',2,2.3); fist(123,64,F,.8,40,'#e4dccb')
    zap([(22,13),(12,26),(20,40),(7,58),(17,74),(10,90),(16,104)]); zap([(148,34),(154,48),(145,58),(153,72),(144,92)])
    b('M66 48L92 42L98 58L82 64L64 60Z',L,3,2.4)
    with T(84,41,s=.8,rot=4):
        rhead(F,STORM); b('M-22 -13Q-20 -22 -14 -25L-16 -39Q6 -48 28 -36L23 -20Q28 -17 28 -12Q4 -20 -22 -13Z','#3b2f45',4,lt='#75608a'); b('M-26 -9Q-10 -18 8 -18L8 -13Q-10 -13 -24 -5Z','#17121b',0,2.2); s('M-14 -23Q4 -29 23 -20','#d9b45a',3); s('M-10 -37L-8 -26M22 -35L19 -27',dark('#3b2f45'),1.6)
        raw(parse(el(-13,-1,7.5)),'none',"#d9b45a",2.2); s('M-6 2Q4 14 8 24','#d9b45a',1.1)
GOLD='#f2b830'
def crown():
    e(0,-8,30,20,GOLD,op=.22); b('M-19 0L-25 -20L-13 -11L-7 -27L1 -13L11 -29L14 -12L26 -20L20 0Q0 7 -19 0Z',GOLD,5,lt='#fff0a0',dk='#a8701c'); s('M-18 -3Q0 4 19 -3','#a8701c',1.8); e(0,-3,3.2,3.6,'#e8402a'); e(1,-4,1,f='#ffd0b0'); e(-11,-4,2,f='#7ff5e6'); e(12,-4,2,f='#7ff5e6'); s('M4 -14L8 -9L5 -6',K,1.4)
    for x,y in((-25,-20),(-7,-27),(11,-29),(26,-20)): e(x,y,2.4,f='#fff0a0',st=K,w=1.6)
def king():
    A=RF; B=('#57504f','#2e2a2d','#81776f'); C=('#86705c','#473a32','#b39c84'); D=('#4b4a55','#26262c','#777788')
    for q in([(120,112,12),(152,104,10),(156,82,8),(146,72,3)],[(40,112,12),(8,106,10),(2,86,8),(12,74,3)]): tail(q,SKIN,(.4,.55,.7),dark(SKIN))
    # the pile holds copies of the squad's weapons
    limb([(46,88,20),(12,84,16),(20,60,11)],D[0],4,True,dk=D[1],lt=D[2])
    with T(20,50,.72,68,-1): smg()
    fist(20,53,D,.8,10)
    limb([(112,84,20),(148,80,16),(137,56,11)],C[0],4,True,dk=C[1],lt=C[2])
    with T(136,49,.68,-68): shotgun()
    fist(136,50,C,.8,-10)
    b('M22 144Q10 122 26 100Q30 76 54 68Q80 52 108 66Q130 74 134 98Q152 122 140 144Q80 152 22 144Z',B[0],9,dk=B[1],lt=B[2])
    for x,y,r,a,fx,F,o in((116,84,.7,-6,-1,D,0),(48,90,.72,6,1,C,0),(108,120,.84,4,-1,C,1),(48,122,.82,2,1,D,1)):
        with T(x,y,r,a*fx,fx): rhead(F,'#ff5a2a',bool(o),big=False)
    limb([(100,72,18),(112,92,15),(98,104,11)],A[0],4,True,dk=A[1],lt=A[2]); claw(96,105,A,.8,-45)
    limb([(66,74,18),(56,92,15),(66,104,11)],A[0],4,True,dk=A[1],lt=A[2]); claw(67,105,A,.8,-120)
    for q in([(18,146,4),(38,150,8),(62,132,9),(84,122,9),(104,142,8),(142,150,3)],[(146,140,3),(122,152,8),(98,132,9),(76,124,9),(56,144,8),(22,138,3)]): tail(q,SKIN,(.2,.35,.65,.8),dark(SKIN))
    s('M74 130Q80 120 88 130Q84 140 76 134',K,9); s('M74 130Q80 120 88 130Q84 140 76 134',SKIN,5.5)
    b('M62 62Q80 50 104 58L112 72L98 86L88 78L78 88L68 78Z','#6d2430',4,lt='#a3414a')
    with T(86,56,s=1.05): rhead(A,'#ffd23c',True); s('M-22 -14L-12 6','#d9a49a',1.8)
    with T(86,35,rot=-5): crown()
# ---------- write
def frag(f): OUT.clear(); f(); return ('<g fill="none" stroke-width="2.8" stroke-linejoin="round" stroke-linecap="round">'+''.join(OUT)+'</g>').replace('"',"'")
if __name__=='__main__':
    for n,L in(('heroes',(rook,ash,boulder,vesper,sable,flint,sonjimon,rook_base)),('bosses',(foreman,brood,colossus,conductor,king))):
        d={f.__name__:frag(f) for f in L}; json.dump(d,open(n+'.json','w'),separators=(',',':')); print(n,os.path.getsize(n+'.json'),{k:len(v) for k,v in d.items()})
