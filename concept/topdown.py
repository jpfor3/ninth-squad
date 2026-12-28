"""Draws the top-down battle mockups as design artboards (project/*.dc.html)."""
import math,random
W,H=844,390; K='#10171a'; F="'Saira Condensed', 'Arial Narrow', sans-serif"
def P(d,f,st='',w=0,x=''): return f'<path d="{d}" fill="{f}"'+(f' stroke="{st}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"' if w else '')+f' {x}/>'
def S(d,c,w,x=''): return P(d,'none',c,w,x)
def E(x,y,a,b,f,st='',w=0,e=''): return f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{a}" ry="{b}" fill="{f}"'+(f' stroke="{st}" stroke-width="{w}"' if w else '')+f' {e}/>'
def R(x,y,w,h,r,f,st='',sw=0,e=''): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{f}"'+(f' stroke="{st}" stroke-width="{sw}"' if sw else '')+f' {e}/>'
def T(x,y,s,t,f='#fff',a='start',st=K,w=3): return f'<text x="{x}" y="{y}" font-size="{s}" text-anchor="{a}" fill="{f}" font-family="{F}" stroke="{st}" stroke-width="{w}" paint-order="stroke" stroke-linejoin="round">{t}</text>'
def G(x,y,s,c,fx=1,rot=0,e=''): return f'<g transform="translate({x:.1f} {y:.1f}) rotate({rot:.0f}) scale({s*fx:.2f} {s:.2f})" {e}>{c}</g>'
def poly(p): return 'M'+'L'.join(f'{x:.1f} {y:.1f}' for x,y in p)+'Z'
def star(a,b,n): return poly([((a if i%2==0 else b)*math.cos(math.pi*i/n),(a if i%2==0 else b)*math.sin(math.pi*i/n)) for i in range(2*n)])
def glow(i,c,o): return f'<radialGradient id="{i}"><stop offset="0" stop-color="{c}" stop-opacity="{o}"/><stop offset=".5" stop-color="{c}" stop-opacity="{o*.35:.2f}"/><stop offset="1" stop-color="{c}" stop-opacity="0"/></radialGradient>'
def rim(i,out,r): return f'<filter id="{i}" x="-25%" y="-25%" width="150%" height="150%"><feMorphology in="SourceAlpha" operator="dilate" radius="{r}" result="a"/><feFlood flood-color="{out}"/><feComposite in2="a" operator="in" result="o"/><feOffset in="SourceAlpha" dx="-1.2" dy="1.2" result="b"/><feComposite in="SourceAlpha" in2="b" operator="out" result="e"/><feFlood flood-color="#ffd2a0" flood-opacity=".8"/><feComposite in2="e" operator="in" result="l"/><feMerge><feMergeNode in="o"/><feMergeNode in="SourceGraphic"/><feMergeNode in="l"/></feMerge></filter>'
D=rim('cat','#0c1214',1.1)+rim('rat','#0c1214',.8)+glow('go','#ff9a3c',.85)+glow('gc','#7ff5e6',.8)+glow('gi','#a8e8ff',.75)+glow('gr','#ff4a2a',.8)
D+='<filter id="b" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="4"/></filter><filter id="n" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".035 .055" numOctaves="4" seed="5"/><feColorMatrix values="0 0 0 0 .05  0 0 0 0 .08  0 0 0 0 .09  1.5 0 0 0 -.6"/></filter><radialGradient id="v" cx=".5" cy=".5" r=".72"><stop offset=".62" stop-color="#080d0f" stop-opacity="0"/><stop offset="1" stop-color="#080d0f" stop-opacity=".7"/></radialGradient>'
# --- camera: steep tilt with light perspective
def cam(u,z,h=0):
    s=.8+.36*z/600; return 422+(u-422)*s, 390*(z/600)*(.8+.2*z/600)-h*s, s
def quad(u,z,w,d,c,e=''): return P(poly([cam(*q)[:2] for q in((u,z),(u+w,z),(u+w,z+d),(u,z+d))]),c,x=e)
def box(u,z,w,d,h,top,front,side,shadow=True):
    a=lambda x,y,q=0: cam(x,y,q)[:2]; o=''
    if shadow: o+=P(poly([a(u+w,z),a(u+w+h*.55,z+h*.12),a(u+w+h*.55,z+d+h*.12),a(u+h*.4,z+d+h*.25),a(u,z+d)]),K,x='opacity=".38"')
    if u+w<422: o+=P(poly([a(u+w,z),a(u+w,z+d),a(u+w,z+d,h),a(u+w,z,h)]),side)
    if u>422: o+=P(poly([a(u,z),a(u,z+d),a(u,z+d,h),a(u,z,h)]),side)
    return o+P(poly([a(u,z+d),a(u+w,z+d),a(u+w,z+d,h),a(u,z+d,h)]),front)+P(poly([a(u,z,h),a(u+w,z,h),a(u+w,z+d,h),a(u,z+d,h)]),top)
def windows(u,z,w,h):
    o=''
    for i in range(int(w//34)):
        for j in range(int(h//30)):
            x,y,s=cam(u+12+i*34,z,h-10-j*30); o+=R(round(x),round(y),round(16*s),round(15*s),1,'#1b2529')
    return o
def car(u,z,c,dk):
    o=box(u,z,96,44,13,c,dk,dk)+box(u+24,z+5,44,34,26,dk,'#1c282c','#1c282c',False)
    x,y,s=cam(u+30,z+9,26); return o+P(poly([cam(*q)[:2] for q in((u+29,z+9,26),(u+63,z+9,26),(u+63,z+35,26),(u+29,z+35,26))]),c)
def ground(boss):
    rn=random.Random(3); o=R(0,0,W,H,0,'#5c6463')
    o+=quad(-200,120,1300,420,'#6b7371')+quad(-200,190,1300,270,'#474f50')+quad(330,-10,210,700,'#474f50')
    for u in range(-150,1000,90):
        if not 300<u<540: o+=quad(u,321,48,7,'#a89d80','opacity=".7"')
    for z in(-5,70,500,570): o+=quad(431,z,7,38,'#a89d80','opacity=".7"')
    for i in range(7):
        o+=quad(338+i*29,150,15,34,'#8f938b','opacity=".55"')+quad(338+i*29,466,15,34,'#8f938b','opacity=".55"')
    for a in(196,454): o+=quad(-200,a-8,530,6,'#858c88')+quad(540,a-8,600,6,'#858c88')
    for _ in range(26):
        x,y=rn.randint(0,W),rn.randint(60,380); d=f'M{x} {y}'
        for _ in range(4): x+=rn.randint(6,17); y+=rn.randint(-6,6); d+=f'L{x} {y}'
        o+=S(d,'#293134',1.2)
    for _ in range(12): o+=E(rn.randint(20,820),rn.randint(90,370),rn.randint(12,30),rn.randint(5,11),'#2b3336',e='opacity=".45"')
    for _ in range(70):
        x,y=rn.randint(0,W),rn.randint(70,385); o+=P(f'M{x} {y}l{rn.randint(2,6)} -{rn.randint(1,4)}l3 3l-4 3Z',rn.choice(('#7f8783','#39423f','#8d8574')))
    o+=R(0,0,W,H,0,'#000',e='filter="url(#n)" opacity=".5"')
    return o
def props():
    b=('#7d8380','#4f5755','#434a49'); it=[]
    def add(z,c): it.append((z,c))
    add(60,box(-120,-60,300,130,96,'#6d6660','#58504b','#474039')+windows(-120,70,300,96))
    add(61,box(200,-60,110,110,64,'#737b7a','#59615f','#4a5250')+windows(200,50,110,64))
    add(62,box(565,-60,170,120,84,'#6e7774','#535c5a','#444c4b')+windows(565,60,170,84))
    add(63,box(760,-60,300,140,110,'#6d6660','#58504b','#474039')+windows(760,80,300,110))
    add(560,box(-80,530,330,120,34,'#757c79','#4f5755','#444b4a')); add(561,box(610,535,400,120,30,'#6f6862','#514a45','#433d39'))
    add(262,car(95,218,'#7b4a38','#52301f')); add(440,car(640,396,'#566a6c','#3a4a4c'))
    for u,z in((250,150),(268,455),(560,140)): add(z+20,box(u,z,56,14,20,'#8f938b','#686e6a','#5a605d'))
    for u,z,h in((590,250,26),(618,262,20),(230,395,24)): add(z+24,box(u,z,26,24,h,'#8a6b48','#654a2f','#553d26'))
    return it
# --- small characters, feet at 0,0
FUR={'ash':('#7d7f80','#45494b','#e0dacd','#ffb52e'),'white':('#e2ddd2','#a29d94','#fffaf0','#6fd0ff'),'red':('#b8622f','#6b3018','#f0d7b8','#ffd35a'),'black':('#3f424c','#1d1f26','#7b7e8a','#9be36a')}
GUN={'shot':P('M-9 -1L-2 -3H17V0H2L-8 4Z','#6b4128')+R(1,-3,19,3,0,'#8d999c'),'smg':R(-6,-3,14,5,1,'#3b464a')+R(8,-2,7,2,0,'#8d999c')+R(3,2,3,7,0,'#3b464a'),'rail':R(-8,-3,14,5,1,'#3b484d')+R(5,-4,23,2,0,'#aab5b6')+R(5,0,23,2,0,'#6f7d82')+R(7,-2,18,2,0,'#7ff5e6'),'rock':R(-13,-5,31,8,3,'#6f7c62')+R(15,-6,5,10,1,'#444e40')+R(-3,-5,3,8,0,'#d99a2c')}
def cat(fur,gear,coat,dk,gun,ang,step=0):
    f,d,l,e=FUR[fur]; fx=-1 if abs(ang)>90 else 1; a=(180-ang if fx<0 else ang); a=(a+180)%360-180
    c=S('M-6 -11C-16 -10 -13 -1 -21 -4',f,3.4)+S(f'M-3 -12L{-6-step} -1',dk,5.5)+S(f'M4 -12L{6+step} -1',coat,5.5)+S(f'M{-8-step} -1H{-4-step}M{5+step} -1H{9+step}','#1b2326',3.6)
    c+=R(-12,-26,6,13,2,'#4a565a')+P('M-7 -11L-8 -25Q0 -29 8 -25L7 -11Z',coat)+P('M-5 -25H6L6 -15H-5Z','#2b363a')+R(-8,-14,16,2.5,0,'#1b2326')
    c+=P('M-12 -36L-14 -50L-4 -43ZM12 -36L14 -50L4 -43Z',f)+P('M-11 -40L-12 -46L-7 -42ZM11 -40L12 -46L7 -42Z','#a8574c')
    c+=P('M-13 -36Q-9 -45 0 -45Q9 -45 13 -36L15 -31L12 -27Q6 -23 1 -23Q-6 -23 -11 -27L-15 -31Z',f)+P('M-3 -28Q1 -31 6 -28Q5 -23 1 -23Q-2 -23 -3 -28Z',l)
    c+=P('M-10 -36L-1 -32L-2 -29Q-8 -28 -10 -36ZM12 -36L4 -32L5 -29Q10 -28 12 -36Z',d)+P('M-9 -34L-2.500 -31.500Q-6 -28.500 -9 -34ZM11 -34L5 -31.500Q8 -28.500 11 -34Z',e)+R(.5,-29,2.4,1.8,.8,'#4a2422')
    if gear=='gog': c+=S('M-12 -38Q0 -43 12 -38','#1b2326',3)+E(-4,-40,3.6,3,'#ff9a3c',K,.8)+E(5,-40,3.6,3,'#ff9a3c',K,.8)
    if gear=='set': c+=S('M-14 -33Q-14 -48 0 -48Q14 -48 14 -33','#2b363a',2.6)+R(-17,-37,5,9,2,'#ff9a3c')+R(12,-37,5,9,2,'#ff9a3c')
    if gear=='hel': c+=P('M-14 -36Q-14 -50 0 -50Q14 -50 14 -36Q0 -41 -14 -36Z','#66735c')+S('M-13 -38Q0 -43 13 -38','#343d32',1.6)
    if gear=='mask': c+=P('M-13 -30Q0 -33 14 -30L10 -25Q4 -22 0 -22Q-6 -23 -11 -26Z','#2f7480')
    c+=P('M-8 -25Q0 -20 8 -25L7 -21Q0 -17 -7 -21Z',{'gog':'#c8432a','set':'#e0902c','hel':'#a3b04a','mask':'#2f7480'}[gear])
    return G(0,0,1,c+G(5,-17,1,GUN[gun]+E(-1,2,2.6,2.6,f),1,a),fx)
def rat(k,step=0):
    dk,b,l='#3c3633','#6a5f58','#857870'
    if k=='run':
        return S('M8 -5C16 -3 15 -11 23 -8','#a3746a',1.8)+S(f'M6 -5L{9+step} 0M-3 -5L{-6-step} 0',dk,3)+P('M12 -4Q12 -15 2 -16Q-7 -16 -10 -12L-18 -7Q-18 -4 -14 -4Q2 -2 12 -4Z',b)+E(-3,-16,3.6,4,l)+E(-3,-16,1.8,2.3,'#a3746a')+E(-10,-10,1.7,1.5,'#ff5a2a')+P('M-15 -5L-14 -2L-12 -5Z','#efe6cc')
    if k=='bomb':
        return rat('run',step)+R(0,-23,11,9,2,'#c8432a')+R(4,-26,2,4,0,'#8d999c')+E(5,-27,2,2,'#ffe07a')
    if k=='gun':
        c=S('M6 -7C15 -4 14 -13 20 -10','#a3746a',1.8)+S(f'M-2 -10L{-4-step} 0M4 -10L{6+step} 0',dk,4)+P('M-6 -8L-7 -21Q0 -25 7 -21L6 -8Z','#6a553f')+R(-6,-12,12,2,0,'#1b2020')+E(6,-30,3.6,4.2,l)
        c+=P('M7 -27Q5 -33 -3 -31L-13 -25Q-13 -22 -9 -22Q5 -21 7 -27Z',b)+P('M-6 -30Q-5 -37 2 -37Q8 -36 8 -29Z','#566057')+E(-5,-27,1.7,1.5,'#ff5a2a')
        return c+R(-20,-17,20,2.6,0,'#7d898c')+R(-9,-18,8,5,1,'#2b3438')
    if k=='shield':
        return rat('gun',step)+P('M-14 -24Q-8 -27 -2 -24V-4Q-8 0 -14 -4Z','#8b968d')+P('M-14 -13L-2 -18V-14L-14 -9Z','#d99a2c')
    if k=='brute':
        c=S('M16 -12C32 -8 30 -24 40 -18','#a3746a',3)+S(f'M-7 -14L{-10-step} -1M9 -14L{12+step} -1',dk,9)+P('M-18 -12Q-24 -36 -6 -44Q18 -48 22 -26Q23 -14 17 -11Z',b)+P('M-14 -14L-14 -34L8 -38L12 -13Z','#59635c')+P('M-14 -26L10 -30V-25L-14 -21Z','#d99a2c')
        c+=E(4,-52,5,6,l)+P('M6 -44Q4 -54 -8 -52L-22 -42Q-22 -37 -16 -37Q2 -34 6 -44Z',b)+P('M-14 -48L-6 -46Q-8 -42 -11 -43Z','#ff5a2a')+P('M-19 -38L-17 -33L-14 -37Z','#efe6cc')+S('M-14 -32L-25 -20',b,8)+R(-42,-24,24,8,2,'#7d898c')+R(-45,-26,5,12,1,'#3b464a')
        return c
def mech():
    def leg(a,b,c,d,c1): return S(f'M{a} -62L{b} {c}L{d[0]} {d[1]-6}',c1,11)+E(b,c,7,7,'#2f383a')+E(b,c,3,3,'#aab5b6')+P(f'M{d[0]-11} {d[1]}L{d[0]-6} {d[1]-9}H{d[0]+6}L{d[0]+11} {d[1]}Z','#2f383a')
    c=leg(-24,-54,-62,(-58,-26),'#3a4344')+leg(26,58,-64,(62,-28),'#3a4344')
    c+=R(20,-128,6,22,1,'#3a4344')+R(31,-124,6,20,1,'#3a4344')
    c+=P('M-44 -84L-34 -112L32 -114L48 -90L42 -56L22 -46H-28L-42 -58Z','#7f7d6c')+P('M-44 -84L-34 -112L32 -114L48 -90L18 -80H-24Z','#a7a48e')+P('M18 -80L48 -90L42 -56L22 -46Z','#55564c')
    c+=P('M-30 -106L-6 -108L-8 -92L-34 -90Z','#1b2529')+E(-19,-98,5,5,'#6a5f58')+E(-21,-99,1.6,1.4,'#ff5a2a')+P('M-10 -76L12 -78L14 -54L-8 -52Z','#1a1210')+E(2,-65,8,9,'#ffb052')+E(2,-65,4,5,'#fff0cc')
    c+=''.join(P(f'M{-38+i*9} -57L{-33+i*9} -57L{-36+i*9} -50L{-41+i*9} -50Z','#d99a2c') for i in range(3))
    c+=leg(-12,-46,-34,(-52,2),'#566060')+leg(16,44,-32,(48,2),'#566060')
    return c+G(-40,-74,1,R(-46,-7,44,14,2,'#6d7469')+R(-52,-10,9,20,2,'#2f383a')+R(-54,-6,3,12,1,'#ff7a2a')+E(0,0,11,11,'#454d4d')+E(0,0,5,5,'#aab5b6'),1,-24)
def icon(k): return {'ice':S('M0 -9V9M-8 -4.500L8 4.500M8 -4.500L-8 4.500','#a8e8ff',2.6),'fire':P('M0 -11C7 -3 9 2 6 7C3 11 -4 11 -6 7C-9 2 -4 -1 -4 -5C-1 -4 1 -7 0 -11Z','#ff7a2a'),'dash':S('M-7 5L0 -2L7 5M-7 -2L0 -9L7 -2','#fff',2.8)}[k]
SQ={'Rook':('ash','gog','#80603f','#8a3526','shot'),'Ash':('white','set','#a56c3c','#6a4426','smg'),'Boulder':('red','hel','#6f7c62','#4a5444','rock'),'Vesper':('black','mask','#3c6a74','#2a4048','rail')}
def scene(boss,hud=True):
    rn=random.Random(21 if boss else 11); o=ground(boss); it=props()
    pos={'Rook':(428,330,-2),'Ash':(368,268,-160),'Boulder':(368,398,168),'Vesper':(484,262,-112)}
    if boss: pos={'Rook':(398,352,-14),'Ash':(318,300,-168),'Boulder':(330,430,12),'Vesper':(436,440,-35)}
    # spawn rift in the road
    rx,rz=(436,40) if not boss else (150,360)
    x,y,s=cam(rx,rz); o+=E(x,y,92,40,'url(#gc)')+P(f'M{x-46:.0f} {y+2:.0f}l16 -8l10 3l18 -8l12 6l20 -4l14 8l-16 8l-14 -2l-14 8l-18 -5l-14 3Z','#7ff5e6')+P(f'M{x-32:.0f} {y+1:.0f}l18 -5l14 1l14 -4l16 4l-14 6l-16 2l-14 1Z','#f4fffc')
    rats=[]
    def put(k,u,z):
        if all(math.hypot(u-a,(z-b)*1.1)>(23 if k!='brute' else 40) for _,a,b in rats) and all(math.hypot(u-p[0],z-p[1])>58 for p in pos.values()) and not(80<u<205 and 205<z<275) and not(630<u<745 and 385<z<450): rats.append((k,u,z))
    if not boss:
        for u,z in((640,318),(182,330)): put('brute',u,z)
        for _ in range(420):
            q=rn.random()
            if q<.4: u,z=rn.gauss(690,95),rn.gauss(325,52)
            elif q<.7: u,z=rn.gauss(150,85),rn.gauss(335,55)
            elif q<.9: u,z=rn.gauss(436,40),rn.uniform(70,190)
            else: u,z=rn.gauss(440,45),rn.uniform(478,520)
            if len(rats)<64 and 60<z<525: put(rn.choices(('run','gun','shield','bomb'),(6,3,1,1))[0],u,z)
    else:
        for _ in range(300):
            q=rn.random()
            if q<.5: u,z=rn.gauss(150,70),rn.gauss(350,55)
            elif q<.75: u,z=rn.gauss(560,40),rn.gauss(440,35)
            else: u,z=rn.gauss(440,45),rn.uniform(90,200)
            if len(rats)<34 and 60<z<520: put(rn.choices(('run','gun','shield','bomb'),(6,3,1,1))[0],u,z)
    if boss:
        tx,ty,_=cam(436,440); o+=E(tx,ty,62,29,'#ff4a2a','#ff6a3a',2,'fill-opacity=".22"')+E(tx,ty,38,18,'#ff4a2a',e='opacity=".3"')
        it.append((330,(lambda x,y,s:E(x+14,y,92,26,K,e='opacity=".45"')+G(x,y,1.2,mech(),e='filter="url(#rat)"'))(*cam(640,325))))
    for k,u,z in rats:
        x,y,s=cam(u,z); near=min(pos.values(),key=lambda p:math.hypot(p[0]-u,p[1]-z)); fx=1 if near[0]<u else -1; r=20 if k=='brute' else 9
        it.append((z,E(x+3,y,r*s,r*.36*s,K,e='opacity=".45"')+G(x,y,s*.86,rat(k,rn.choice((0,2,3))),fx,e='filter="url(#rat)"')))
    P2={}
    for n,(u,z,a) in pos.items():
        x,y,s=cam(u,z); P2[n]=(x,y,s,a); you=n=='Rook'
        it.append((z+.1,E(x,y,17,7.5,'#7ff5e6' if you else K,'#7ff5e6' if you else '#d5dedd',1.6 if you else .8,f'fill-opacity="{.25 if you else .4}"')+G(x,y,s,cat(*SQ[n],a,1),e='filter="url(#cat)"')))
    for u,z in((520,372),(546,300),(300,372),(262,318),(470,205)):
        x,y,s=cam(u,z); it.append((z,E(x+1,y+2,5,2,K,e='opacity=".5"')+P(f'M{x-5:.0f} {y:.0f}l3 -6h5l3 6l-5 3Z','#ffcb3d',K,.8)))
    o+=''.join(c for _,c in sorted(it,key=lambda q:q[0]))
    def muz(n,l):
        x,y,s,a=P2[n]; r=math.radians(a); return x+(5 if abs(a)<90 else -5)+l*s*math.cos(r),y-17*s+l*s*math.sin(r),r
    # frost shotgun
    x,y,r=muz('Rook',21); o+=P(f'M{x:.0f} {y:.0f}L{x+118*math.cos(r-.3):.0f} {y+118*math.sin(r-.3):.0f}Q{x+136*math.cos(r):.0f} {y+136*math.sin(r):.0f} {x+118*math.cos(r+.3):.0f} {y+118*math.sin(r+.3):.0f}Z','#a8e8ff',x='opacity=".28"')
    for _ in range(26):
        a=r+rn.uniform(-.28,.28); q=rn.uniform(10,122); l=rn.uniform(5,10); px,py=x+q*math.cos(a),y+q*math.sin(a); o+=S(f'M{px:.0f} {py:.0f}l{l*math.cos(a):.1f} {l*math.sin(a):.1f}',rn.choice(('#fff','#a8e8ff')),2)
    o+=G(x,y,1,P(star(9,4,7),'#fff'))
    # storm smg chains to nearest rats
    x,y,r=muz('Ash',16); d=f'M{x:.0f} {y:.0f}'; ax,ay=P2['Ash'][:2]; hit=[]
    left=sorted((cam(u,z)[:2] for k,u,z in rats if cam(u,z)[0]<ax-20),key=lambda p:math.hypot(p[0]-ax,p[1]-ay))[:5]
    for hx,hy in left: d+=f'L{(x+hx)/2+rn.randint(-5,5):.0f} {(y+hy-9)/2+rn.randint(-7,7):.0f}L{hx:.0f} {hy-9:.0f}'; x,y=hx,hy-9; hit.append((x,y))
    o+=S(d,'#ffe07a',5,'opacity=".35"')+S(d,'#ffe07a',2.2)+S(d,'#fff',.9)+''.join(G(a,b,1,P(star(7,3,6),'#fff3b0')) for a,b in hit)
    # railgun
    x,y,r=muz('Vesper',29); L=112 if not boss else 196; d=f'M{x:.0f} {y:.0f}L{x+L*math.cos(r):.0f} {y+L*math.sin(r):.0f}'; o+=S(d,'#7ff5e6',6,'opacity=".35"')+S(d,'#7ff5e6',2.4)+S(d,'#fff',1)
    # rocket blast
    x,y,r=muz('Boulder',20); bx,by=(x-128,y+16) if not boss else (x+168,y+20)
    o+=S(f'M{x:.0f} {y:.0f}Q{(x+bx)/2:.0f} {y-20:.0f} {bx:.0f} {by:.0f}','#efe4d2',4,'opacity=".4"')+E(bx,by,58,40,'url(#go)')+G(bx,by-3,1,P(star(27,15,9),'#ff7a2a')+P(star(18,10,8),'#ffcf5a')+P(star(9,5,7),'#fff'),1,12)+''.join(E(bx+a,by+b,c,c,'#39423f',e='opacity=".6"') for a,b,c in((-20,-18,7),(18,-22,9),(2,-30,8)))
    if boss:
        mx,my,s=cam(640,325); o+=E(mx-88,my-62,26,26,'url(#go)')+E(mx-94,my-58,5,5,'#ffe9b0')+T(mx-(6 if hud else 130)*(-1 if hud else 1),my-(150 if hud else 104),17,'CRIT 4,820','#ffe07a','middle')
    else:
        # locked street and weapon locker: spend scrap to open the map
        x,y,s=cam(790,330); o+=R(764,128,72,22,5,'#f2ead8',K,1.2)+P('M772 142l3 -7h6l3 7l-6 3Z','#e0a020',K,.8)+T(792,144,15,'750','#1b2326','start','none',0)
    fx,fy,_,_=P2['Rook']; o+=T(fx+100,fy-38,15,'Frozen','#cdf3ff','middle')+T(hit[-1][0],hit[-1][1]-16,14,'x5','#ffe07a','middle')
    o+=R(0,0,W,H,0,'url(#v)')
    if not hud: return D,o
    # HUD
    def face(n,x,y,r,i,c): return E(x,y,r,r,'#24363b',c,1.8)+f'<clipPath id="f{i}"><circle cx="{x}" cy="{y}" r="{r-1}"/></clipPath><g clip-path="url(#f{i})">{G(x,y+r*2.35,r*.066,cat(*SQ[n],0))}</g>'
    o+=face('Rook',32,30,19,0,'#7ff5e6')+T(58,24,16,'Rook')+R(58,29,92,7,2,K)+R(59,30,70,5,1,'#e8503a')+R(58,38,70,5,1,K)+R(59,39,44,3,1,'#7ff5e6')
    for i,(n,h,w) in enumerate((('Vesper',.7,'Mia'),('Ash',.9,'Bot'),('Boulder',.5,'Bot'))): o+=face(n,24+0*i,64+i*27,11,i+1,'#aab5b6')+T(40,63+i*27,13,f'{n}, {w}')+R(40,67+i*27,56,4,1,K)+R(41,68+i*27,round(54*h),2,1,'#e8503a')
    o+=T(422,24,20,'Wave 15' if boss else 'Wave 14',a='middle')
    o+=(T(422,42,15,'Iron Colossus','#ffcf7a','middle')+R(302,47,240,7,2,K)+R(303,48,150,5,1,'#e8503a')+''.join(R(302+60*i,47,1.500,7,0,K) for i in(1,2,3))) if boss else (T(422,41,14,'64 rats left','#e6dfd0','middle')+R(362,46,120,5,2,K)+R(363,47,74,3,1,'#ffcf7a'))
    o+=P('M722 28l4 -9h7l4 9l-8 4Z','#ffcb3d',K,1)+T(742,30,17,'1,240','#ffcb3d')+R(800,12,30,30,6,K,e='opacity=".75"')+R(809,20,4,14,1,'#fff')+R(817,20,4,14,1,'#fff')
    o+=E(74,322,38,38,K,'#fff',1.8,'fill-opacity=".3" stroke-opacity=".65"')+E(88,316,16,16,'#fff',e='opacity=".8"')
    for x,y,r,c,i in((786,326,34,'#ff9a3c',G(-6,1,1.35,GUN['shot'])),(724,346,21,'#a8e8ff',icon('ice')),(738,294,21,'#ff7a2a',icon('fire')),(792,268,20,'#fff',icon('dash'))): o+=E(x,y,r,r,K,c,2.2,'fill-opacity=".68"')+G(x,y,1,i)
    print('boss' if boss else 'swarm',len(rats),'rats'); return D,o
def board(name,title,alt,boss):
    d,s=scene(boss)
    open(f'project/{name}.dc.html','w').write(f'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Saira+Condensed:wght@600&amp;display=swap">
<style>
body{{margin:0}}
</style>
</helmet>
<div style="width: 844px; height: 390px; overflow: hidden; background: #10171a">
<svg role="img" aria-label="{alt}" width="844" height="390" viewBox="0 0 844 390" style="display: block; font-weight: 600"><defs>{d}</defs>{s}</svg>
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":844,"height":390}}}}'>
class Component extends DCLogic {{
renderVals() {{ return {{}}; }}
}}
</script>
</body>
</html>
''')
def field(name,boss):
    d,s=scene(boss,False); open(f'ref/{name}.html','w').write(f'<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Saira+Condensed:wght@600&display=swap"><body style="margin:0;font-weight:600"><svg width="844" height="390" viewBox="0 0 844 390" style="display:block"><defs>{d}</defs>{s}</svg>')
if __name__=='__main__':
    field('field',False); field('field-boss',True)
    board('SwarmWave','Swarm wave, top-down','Top-down street battle: four small armed cats in the middle of a crossroads surrounded by dozens of rats',False)
    board('BossWave','Boss wave, top-down','Top-down street battle: four small armed cats fight a large rat-driven walker and its escort',True)
