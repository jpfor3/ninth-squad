"""python3 pack_maps.py -> pack_maps.html + map_*.html + art/pack_maps.json; `python3 pack_maps.py render` also renders the PNGs into art/."""
import sys,os,json,random,math,subprocess
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','..','concept')); sys.dont_write_bytecode=True
from topdown import *
import topdown as td
Z=3; W,H=1600,1000
def page(w,h,s,defs=''): return f'<!DOCTYPE html><body style="margin:0;background:transparent;overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="display:block"><defs>{td.D}{defs}</defs>{s}</svg>'
# ---- props: x 0 = left of the base, y 0 = bottom of the base
def bx(w,d,h,top,front,extra=''): return P(f'M{w-2} 0h14l6 {-d*.5:.0f}v{-d*.5:.0f}h-20Z',K,x='opacity=".32"')+R(0,-h-d,w,d+h,1,front,K,2)+R(1,-h-d+1,w-2,d-1,0,top)+S(f'M1 {-h}H{w-1}','#ffffff',1.2,'opacity=".25"')+extra
def wheels(w): return ''.join(E(x,-4,8,8,'#14191b',K,1)+E(x,-4,4,4,'#6b6660') for x in(24,44,w-44,w-24))
def boxcar(c,dk,lt,w=190):
    s=P(f'M{w} 0h14l6 -14v-30h-20Z',K,x='opacity=".32"')+wheels(w)+R(4,-12,w-8,7,0,'#23282a')
    s+=G(0,-8,1,R(0,-68,w,68,2,dk,K,2)+R(1,-67,w-2,26,1,c)+S(f'M1 -41H{w-1}',lt,1.4,'opacity=".6"')+S(''.join(f'M{x} -66V-42' for x in range(20,w-10,24)),dk,1.6)+S(''.join(f'M{x} -38V-3' for x in range(12,w-5,12) if not 66<x<w-66),'#000',1.4,'opacity=".28"')+R(68,-38,w-136,36,0,c,K,1.6)+S(f'M{w/2} -38V-2',K,1.6)+R(w/2-8,-22,5,8,0,lt)+R(20,-30,30,12,0,lt,e='opacity=".55"')+P(f'M{w-52} -4l5 -14l9 6l8 -10l6 18Z','#a4572c',x='opacity=".6"')+P('M8 -3l4 -10l12 4l3 6Z','#a4572c',x='opacity=".6"'))
    return s
def flat(w=160): return P(f'M{w} 0h12l6 -12v-14h-18Z',K,x='opacity=".32"')+wheels(w)+R(0,-44,w,36,1,'#4d3a30',K,2)+R(1,-43,w-2,25,0,'#7b6049')+S(''.join(f'M{x} -43v25' for x in range(12,w,12)),'#564130',1.3)+''.join(R(16+i*8,-54+i*9,w-32-i*10,8,4,'#8d8a80',K,1.4)+E(w-16-i*2,-50+i*9,3.4,4,'#23282a',K,1) for i in range(3))+S(f'M46 -55v32M{w-52} -55v32','#c98f2c',2.6)
def cont(c,dk,lt,w=130,d=30,h=42,label=''): return bx(w,d,h,c,dk,S(''.join(f'M{x} {-h+4}V-4' for x in range(8,w-4,7)),'#000',1.6,'opacity=".25"')+S(''.join(f'M{x} {-h-d+3}v{d-5}' for x in range(8,w-4,14)),dk,1.4)+''.join(R(x,y,6,5,0,lt) for x in(1,w-7) for y in(-6,-h+1))+(R(18,-31,52,18,0,lt,e='opacity=".8"')+f'<text x="44" y="-17" font-size="14" font-weight="700" text-anchor="middle" fill="{dk}" font-family="Arial Narrow,Arial">{label}</text>' if label else '')+P(f'M{w-34} -3l6 -16l8 8l8 -5l4 13Z','#7a4227',x='opacity=".65"'))
def bollard(): return E(9,-2,15,7,K,e='opacity=".35"')+R(0,-20,16,20,4,'#2b3437',K,2)+E(8,-21,12,7,'#4a575a',K,2)+E(6,-23,6,2.6,'#7b8a8c')+R(1,-10,14,4,0,'#c98f2c')
def barrel(c,dk): return E(16,-2,16,7,K,e='opacity=".32"')+P('M0 -30V-6Q12 4 24 -6V-30Z',dk,K,2)+P('M2 -29V-6Q5 -2 9 -1V-27Z','#fff',x='opacity=".14"')+E(12,-31,12,7,c,K,2)+E(16,-31,2.4,1.6,K)+S('M0 -21Q12 -12 24 -21M0 -12Q12 -3 24 -12',K,1.3,'opacity=".6"')
def barrels(): return G(12,-10,1,barrel('#7d6a3b','#574826'))+G(0,0,1,barrel('#8b4a31','#5f301f'))+G(27,0,1,barrel('#54706f','#384d4d'))+P('M8 -13h9l-4.500 -8Z','#ffcf5a')
def crane(): return bx(64,34,16,'#6c7270','#474f50')+R(10,-150,16,112,0,'#a8751f',K,2)+R(40,-138,16,124,0,'#c98f2c',K,2)+S('M26 -140L40 -118M40 -118L26 -96L40 -74L26 -52L40 -30','#8a5d17',4)+R(4,-160,60,16,0,'#d9a23c',K,2)+S(''.join(f'M{x} -145l8 -14' for x in range(8,56,14)),K,4,'opacity=".75"')+R(43,-34,10,14,0,'#1b2529')+E(48,-128,3,3,'#ffe6a0')+E(14,-8,3,3,K)+E(50,-8,3,3,K)
def sand():
    s=P('M88 0h12l4 -12l-10 -8Z',K,x='opacity=".3"')
    for row,(y,n,o) in enumerate(((-24,3,16),(-13,4,2),(-1,4,4))): s+=''.join(P(f'M{o+i*21} {y}q-4 -14 8 -14h8q12 1 8 14Z',('#8c8064','#7b7056','#968a6d')[(i+row)%3],K,1.8)+S(f'M{o+5+i*21} {y-9}h9','#b5a988',1.4) for i in range(n))
    return s
def cage(): return P('M52 0h12l5 -12v-12h-17Z',K,x='opacity=".3"')+R(0,-66,52,66,1,'#171d20',K,2)+R(1,-65,50,20,0,'#3d4345')+E(26,-14,15,9,'#3b2f2c')+E(17,-20,5,5,'#4b3d38')+E(18.500,-21,1.4,1.4,'#ff6a3a')+E(27,-9,1,1,K)+S('M1 -45H51M1 -3H51M1 -24H51','#8a8580',3)+S(''.join(f'M{x} -45V-2M{x} -64v19' for x in range(5,52,7)),'#77736f',2)+R(20,-30,12,12,1,'#a87a2a',K,1.4)+E(26,-24,2,2.6,K)
def pillar(): return bx(58,34,58,'#5a4a4f','#3b2e35',S('M1 -44H57M1 -30H57M1 -16H57M20 -57v13M40 -44v14M14 -30v14M36 -16v15','#241a20',1.8)+R(-3,-64,64,9,0,'#6d5a5f',K,1.8)+R(8,-86,42,22,0,'#4a3b41')+S('M14 -6L24 -24L19 -34L30 -50','#7ff5e6',2,'opacity=".8"'))
def spikes(): return P('M70 0h12l3 -10h-14Z',K,x='opacity=".3"')+R(0,-12,70,12,1,'#4a3429',K,2)+''.join(P(f'M{x} -9L{x+d} {-34-(x%3)*3}L{x+9} -9Z','#8d8780',K,1.6) for x,d in((4,-1),(16,8),(28,2),(40,10),(53,6)))+S('M2 -8H68','#7b5a40',2)
def buffer(): return P('M34 0h12l4 -16v-20h-16Z',K,x='opacity=".3"')+R(0,-52,12,52,1,'#4b3a30',K,2)+R(24,-52,12,52,1,'#4b3a30',K,2)+R(-4,-52,44,18,1,'#a13d2a',K,2)+S('M4 -36l8 -14M18 -36l8 -14M31 -36l7 -13','#d8cdb6',4)
PR=[('wagon_rust',216,86,4,80,boxcar('#8a4e34','#5e3323','#d8a98a')),('wagon_green',216,86,4,80,boxcar('#5c6a50','#3e4938','#aeb596')),('wagon_flat',184,66,4,58,flat()),
 ('cont_red',156,82,4,78,cont('#8d4837','#66301f','#d2b096',label='KAT-9')),('cont_teal',156,82,4,78,cont('#3f7474','#2a5152','#a9c9c2',label='BAY 2')),('cont_ochre',156,82,4,78,cont('#a07b35','#74561f','#e0cc98')),
 ('bollard',38,42,8,34,bollard()),('barrel',38,48,4,42,barrel('#8b4a31','#5f301f')),('barrels',66,60,4,54,barrels()),('crane',92,172,4,166,crane()),('sandbags',112,48,6,42,sand()),('cage',76,76,4,70,cage()),('pillar',88,104,8,98,pillar()),('spikes',92,50,5,44,spikes()),('buffer',62,62,8,56,buffer())]
man={}; x=y=row=0; body=''
for n,w,h,ax,ay,c in PR:
    if x+w+2>680: x=0; y+=row+2; row=0
    man[n]=[x*Z,y*Z,w*Z,h*Z,ax,ay]; body+=f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}">{c}</svg>'; x+=w+2; row=max(row,h)
HT=y+row+2
open(HERE+'/pack_maps.html','w').write(page(680,HT,body)); json.dump(man,open(HERE+'/../art/pack_maps.json','w'))
# ---- grounds
rn=random.Random(9)
def cracks(n,c,y0=200,y1=970):
    o=''
    for _ in range(n):
        x,y=rn.randint(0,W),rn.randint(y0,y1); d=f'M{x} {y}'
        for _ in range(4): x+=rn.randint(6,20); y+=rn.randint(-7,7); d+=f'L{x} {y}'
        o+=S(d,c,1.3)
    return o
def stains(n,c,op,y0=210,y1=980): return ''.join(E(rn.randint(10,1590),rn.randint(y0,y1),rn.randint(12,44),rn.randint(5,15),c,e=f'opacity="{op}"') for _ in range(n))
def bits(n,cs,y0=200): return ''.join(P(f'M{rn.randint(0,W)} {rn.randint(y0,990)}l{rn.randint(2,6)} -{rn.randint(1,4)}l3 3l-4 3Z',rn.choice(cs)) for _ in range(n))
def noise(r,g,b,op): return R(0,0,W,H,0,'#000',e=f'filter="url(#m)" opacity="{op}"'),f'<filter id="m" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".03 .05" numOctaves="4" seed="8"/><feColorMatrix values="0 0 0 0 {r}  0 0 0 0 {g}  0 0 0 0 {b}  1.5 0 0 0 -.6"/></filter>'
def bld(x,w,y1,h,top,front,win=1,extra='',lit=0):
    s=R(x,y1,w,18,0,K,e='opacity=".38"')+R(x,-10,w,y1-h+10,0,top)+R(x+8,-10,w-16,max(0,y1-h-2),0,'#000',e='opacity=".13"')+R(x,y1-h,w,h,0,front)+R(x,y1-h,w,6,0,'#fff',e='opacity=".14"')+R(x,y1-10,w,10,0,'#000',e='opacity=".2"')
    if win:
        for i in range(int((w-20)//52)):
            for j in range(int((h-20)//42)):
                X,Y=x+18+i*52,y1-h+16+j*42; l=rn.random()<lit; s+=R(X,Y,28,25,1,'#d9a558' if l else '#1b2529')+S(f'M{X+14} {Y}v25M{X} {Y+12}h28',front,1.6)+S(f'M{X} {Y+25}h28','#a89d90',2,'opacity=".5"')
    return s+extra
def vents(x,w,y,h,c,n=4): return ''.join(R(x+20+i*(w-60)//n,y+rn.randint(0,max(1,h-30)),40,24,2,c,K,1.5)+S(f'M{0} 0','#000',1) for i in range(n))
def roof(x,w,y,rim_,top,extra=''): return R(x-7,y-10,w+14,W,0,K,e='opacity=".35"')+R(x,y,w,H-y+20,0,rim_)+R(x+9,y+9,w-18,H-y+20,0,top)+extra
def lamp(x,y,c='go',r=120,op=.4): return E(x,y,r,r*.6,f'url(#{c})',e=f'opacity="{op}"')
def shutter(x,y,w,h,c='#2a2f30',l='#4b5150'): return R(x,y,w,h,1,c,K,2)+S(''.join(f'M{x+3} {q}h{w-6}' for q in range(int(y)+10,int(y+h),11)),l,2.2)
def txt(x,y,s,t,c): return f'<text x="{x}" y="{y}" font-size="{s}" text-anchor="middle" fill="{c}" font-weight="700" letter-spacing="3" font-family="Arial Narrow,Arial">{t}</text>'
# -- rail yard
o=R(0,0,W,H,0,'#6e6050')+''.join(P(f'M{rn.randint(0,W)} {rn.randint(200,W)}l4 -3l4 3l-4 3Z',rn.choice(('#83745f','#54493e','#927f66','#5f5347'))) for _ in range(5200))
o+=R(700,0,200,H,0,'#565049')+S('M702 0V1000M898 0V1000','#8b7f6c',4)
for u in range(0,1000,70): o+=R(797,u,6,36,0,'#b39a68',e='opacity=".5"')
def track(y): 
    s=R(0,y-26,W,52,0,'#4d443b',e='opacity=".75"')+''.join(R(x,y-22,11,44,1,rn.choice(('#5b4230','#4c3728','#654a36')),K,.8) for x in range(4,W,27))
    return s+''.join(R(0,y+q+3,W,4,0,'#1f1a17',e='opacity=".55"')+R(0,y+q-2,W,5,0,'#96532f')+R(0,y+q-2,W,1.8,0,'#c9a284') for q in(-14,14))
TR=(330,460,590,720)
for y in TR: o+=track(y)
for q in(-14,14): o+=S(f'M180 {460+q}C260 {460+q} 330 {590+q} 420 {590+q}M1180 {590+q}C1260 {590+q} 1330 {720+q} 1420 {720+q}','#1f1a17',6,'opacity=".5"')+S(f'M180 {459+q}C260 {459+q} 330 {589+q} 420 {589+q}M1180 {589+q}C1260 {589+q} 1330 {719+q} 1420 {719+q}','#a8613a',4)
for y in TR:  # plank crossing
    for i in range(3): o+=R(690,y-23+i*16,220,13,0,'#7b6248',K,1.2)+S(f'M700 {y-17+i*16}h200','#5b4632',1)
    o+=S(f'M690 {y-14}h220M690 {y+14}h220','#c9a284',2)+''.join(P(f'M{x} {y-34}h16l-10 8h-16Z','#c98f2c') for x in(700,730,760,790,820,850,880))
o+=stains(46,'#2a211c',.38)+stains(24,'#8a4a28',.28)+cracks(24,'#352c26')+bits(200,('#9a8a70','#3f362f','#a8613a'))
for x in(120,560,1010,1480): o+=R(x,388,30,18,1,'#4b5150',K,1.6)+S(f'M{x+15} 397l12 -16','#c98f2c',3)+E(x+27,380,3.5,3.5,'#c8432a',K,1)
arch=lambda x,l=0: P(f'M{x} 232V150Q{x+55} 96 {x+110} 150V232Z','#17191a','#a5907a',5)+S(f'M{x+38} 232V128M{x+72} 232V128M{x} 172h110','#2f2b28',3)+(E(x+55,170,40,30,'url(#go)') if l else '')+S(f'M{x+38} 232v16M{x+72} 232v16','#a8613a',4)
o+=bld(0,450,234,130,'#7a4a35','#84492f',0,arch(24)+arch(168,1)+arch(312)+R(0,104,450,12,0,'#c7b394'))+S(''.join(f'M{x} 0V96' for x in range(30,450,30)),'#5a3426',2)
o+=bld(450,220,228,92,'#6b655a','#57504a',1,lit=.4)+vents(450,220,20,70,'#857c6e',3)
o+=bld(930,300,236,104,'#5d6156','#4d5148',0,shutter(950,166,110,70)+shutter(1090,166,110,70)+R(930,138,300,20,0,'#b8862e')+txt(1080,154,16,'GOODS 4','#2a211c'))+vents(930,300,20,80,'#757a6b',3)
o+=bld(1230,370,230,86,'#74493a','#64382a',1,lit=.35)+S(''.join(f'M{x} 0V140' for x in range(1250,1600,30)),'#5a3426',2)
o+=roof(0,640,850,'#8c7a62','#5c4a3d',S(''.join(f'M{x} 860V1000' for x in range(30,630,26)),'#4a3a30',2)+R(60,890,150,60,2,'#7f8f8c',K,2)+S('M90 890v60M120 890v60M150 890v60M180 890v60M60 920h150','#3c4744',2)+R(330,890,150,60,2,'#7f8f8c',K,2)+S('M360 890v60M390 890v60M420 890v60M450 890v60M330 920h150','#3c4744',2))
o+=roof(960,640,850,'#7d7568','#55514a',vents(960,640,890,60,'#8b8474',4)+E(1520,930,34,30,'#6b4030',K,2)+E(1520,926,24,20,'#1b1a19'))
o+=lamp(223,250,r=150,op=.55)+lamp(1080,250,op=.35)+lamp(800,120,op=.25)
n,d=noise(.13,.07,.04,.55); open(HERE+'/map_railyard.html','w').write(page(W,H,o+n,d))
# -- harbour
o=R(0,0,W,H,0,'#53706e')+S(''.join(f'M{x} 0V{H}' for x in range(0,W,100))+''.join(f'M0 {y}H{W}' for y in range(0,H,70)),'#40595a',1.6)
o+=''.join(R(rn.randrange(0,W,100)+1,rn.randrange(210,H,70)+1,98,68,0,rn.choice(('#5f7d79','#48635f','#3f5b5c')),e='opacity=".5"') for _ in range(46))
o+=R(700,0,200,800,0,'#3c5355')+S('M704 0V400M896 0V400','#93a69c',3)+R(0,430,W,170,0,'#3c5355')+S('M0 432H1600M0 598H1600','#93a69c',3)
for u in range(0,W,96): o+=R(u,512,50,6,0,'#c9a04a',e='opacity=".65"')
for x in range(1000,1500,125): o+=R(x,262,112,128,0,'none','#c9a04a',3,'opacity=".5"')+txt(x+56,376,20,f'B{(x-1000)//125+1}','#c9a04a')
for y in(752,772): o+=R(0,y,W,3.5,0,'#22393b')+R(0,y+3,W,1.4,0,'#8fb0a8')
for _ in range(34):  # puddles with sky light
    x,y=rn.randint(20,1580),rn.randint(250,730); a,b=rn.randint(20,62),rn.randint(7,19); o+=E(x,y,a,b,'#1f3d42',e='opacity=".7"')+E(x+a*.15,y+b*.1,a*.72,b*.62,'#5d9a9b',e='opacity=".38"')+S(f'M{x-a*.4:.0f} {y-b*.2:.0f}h{a*.6:.0f}','#c4e6dc',1.4,'opacity=".6"')
o+=cracks(46,'#24393b')+bits(130,('#8fa8a0','#263c3e','#a89468'))
def water(x,y,w,h):
    s=R(x,y,w,h,0,'#123f49')+R(x,y,w,24,0,'#2c4142')+S(''.join(f'M{q} {y+1}v22' for q in range(x+20,x+w,40)),'#1c2f31',2)+R(x,y+24,w,22,0,'#0a2830',e='opacity=".8"')
    for _ in range(w*h//1500): X,Y=rn.randint(x,x+w-42),rn.randint(y+34,y+h); s+=S(f'M{X} {Y}q10 -5 20 0t20 0',rn.choice(('#2a6c74','#3d8a8d','#1c5560')),1.8,'opacity=".7"')
    s+=''.join(S(f'M{rn.randint(x,x+w-20)} {rn.randint(y+40,y+h)}h{rn.randint(6,18)}','#a9dcd2',1.4,'opacity=".6"') for _ in range(w//22))
    return s+R(x-5,y-7,w+10,7,0,'#a7b5a8')
o+=water(-6,800,706,206)+water(900,800,706,206)
def edge(x): return R(x-4,793,8,220,0,'#a7b5a8')
o+=water(300,660,220,150).replace('height="24" rx="0" fill="#2c4142"','height="24" rx="0" fill="#2c4142"')+R(300,792,220,10,0,'#123f49')+R(300,800,220,46,0,'#123f49')+R(294,653,6,147,0,'#a7b5a8')+R(520,653,6,147,0,'#a7b5a8')+edge(700)+edge(900)
o+=''.join(R(704,y,192,17,0,rn.choice(('#5f5644','#6d624c','#574e3f')),K,1) for y in range(800,1000,19))
# boat in the slip, freighter outside
o+=P('M345 706Q410 676 476 706V850Q410 900 345 850Z','#081f26',x='opacity=".6"')+P('M352 720Q410 676 468 720V828Q410 868 352 828Z','#8a3f31',K,2.5)+P('M362 726Q410 692 458 726V822Q410 854 362 822Z','#8f8468')+R(380,752,60,56,3,'#c9c3ae',K,2)+R(384,784,52,20,1,'#1b3a42')+E(410,734,7,5,'#4b5150',K,1.5)
o+=P('M960 880Q975 866 1010 866H1610V1010H1000Z','#071d23',x='opacity=".7"')+P('M968 888Q990 862 1030 862H1610V1010H1010Z','#7c3c30',K,3)+P('M990 892Q1005 876 1036 876H1610V1010H1022Z','#5b6a66')
for i,c in enumerate(('#a07b35','#3f7474','#8d4837','#54706f','#8d4837')): o+=R(1060+i*84,896,78,50,0,c,K,2)+S(''.join(f'M{1068+i*84+q*10} 898v46' for q in range(7)),'#000',1.5,'opacity=".25"')+R(1060+i*84,950,78,50,0,('#3f7474','#8d4837','#54706f','#a07b35','#3f7474')[i],K,2)
o+=R(1500,880,100,120,2,'#c9c3ae',K,2)+R(1508,930,84,24,1,'#17343b')
o+=bld(0,340,226,112,'#3d6466','#2f5356',0,shutter(24,150,120,76,'#1f3033','#3c5356')+shutter(190,150,120,76,'#1f3033','#3c5356')+R(0,120,340,20,0,'#c5d2c6')+txt(170,137,18,'PIER 13','#1f3d42'))+S(''.join(f'M{x} 0V110' for x in range(24,340,24)),'#2d5052',2)
o+=bld(340,330,220,86,'#5b6f6c','#4a5f5d',1,lit=.35)+vents(340,330,20,90,'#7b908b',4)
o+=bld(930,380,218,90,'#7a4a3d','#63392f',0,''.join(shutter(950+i*90,148,72,70,'#1f3033','#3c5356') for i in range(4)))+S(''.join(f'M{x} 0V124' for x in range(954,1310,24)),'#5f382e',2)
o+=bld(1310,290,232,108,'#3f5a5c','#34494c',1,lit=.3)+vents(1310,290,20,70,'#688080',3)
o+=lamp(84,250,op=.4)+lamp(800,260,'gi',200,.22)+lamp(1130,240,op=.32)+lamp(1470,560,'gi',200,.2)
n,d=noise(.01,.1,.12,.5); open(HERE+'/map_harbour.html','w').write(page(W,H,o+n,d))
# -- rat citadel
BR=('#4a383f','#432f38','#523f45','#3b2b33'); FL=('#54474d','#4b3f46','#5b4d52','#463a41')
def brick(x,y,w,h,mort='#1f161c',cols=BR,bw=34,bh=14):
    s=f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'+R(0,0,w,h,0,mort)
    for j in range(h//bh+1):
        for i in range(-1,w//bw+1): s+=R(i*bw+(j%2)*bw//2+1,j*bh+1,bw-2,bh-2,1,rn.choice(cols))
    return s+'</svg>'
o=R(0,0,W,H,0,'#2e242a')+brick(0,0,W,H,'#33282e',FL,80,50)
o+=R(700,0,200,H,0,'#2a1f27',e='opacity=".45"')+R(0,400,W,200,0,'#2a1f27',e='opacity=".45"')
for a in(700,896): o+=R(a,0,4,H,0,'#7a6455',e='opacity=".6"')
for a in(400,596): o+=R(0,a,W,4,0,'#7a6455',e='opacity=".6"')
crown='M-46 22L-54 -22L-26 0L0 -34L26 0L54 -22L46 22Z'
o+=E(800,500,150,92,'#30232b','#7a6455',5)+E(800,500,128,76,'none','#7a6455',2)+G(800,500,1.35,P(crown,'#7a4038',K,2)+R(-46,24,92,9,0,'#7a4038',K,2))
o+=stains(40,'#160f14',.45)+stains(9,'#5e2320',.4)+cracks(60,'#1a1217')+bits(230,('#76666a','#2a1f26','#8a7a6a'))
def rift(pts,w=5):
    d='M'+'L'.join(f'{a} {b}' for a,b in pts); return S(d,'#37c9bd',w*4,'opacity=".16" filter="url(#b)"')+S(d,'#0d2a2c',w*2)+S(d,'#46b8ae',w)+S(d,'#c6fff6',w*.35)
for q in([(250,250),(290,300),(270,350),(330,390),(400,470)],[(630,520),(660,560),(640,620),(690,680),(680,760)],[(980,470),(950,420),(990,370),(975,310),(1030,260)],[(1220,520),(1290,560),(1300,630),(1370,680),(1360,760)],[(330,390),(390,370),(420,330)],[(1300,630),(1250,680),(1262,720)]): o+=rift(q,3.6)
def pit(x,y,w,h): return R(x-14,y-14,w+28,h+28,4,'#6d5a5f',K,3)+S(''.join(f'M{x-14+i} {y-14}v14M{x-14+i} {y+h}v14' for i in range(28,w+20,28)),'#33262c',2)+R(x,y,w,h,0,'#0b1a1f',K,2)+R(x+1,y+1,w-2,28,0,'#33262c')+S(f'M{x} {y+14}h{w}'+''.join(f'M{x+q} {y+1}v13M{x+q+14} {y+14}v14' for q in range(20,w,30)),'#1a1217',2)+f'<svg x="{x}" y="{y+29}" width="{w}" height="{h-29}">'+R(0,0,w,h,0,'#123c40')+E(w/2,(h-20)/2,w*.6,h*.6,'url(#gc)')+''.join(S(f'M{rn.randint(0,w-40)} {rn.randint(8,h-32)}q12 -7 24 0t24 0','#9ff5ea',2,'opacity=".65"') for _ in range(9))+'</svg>'
o+=lamp(515,490,'gc',230,.42)+lamp(1095,490,'gc',230,.42)+pit(440,445,150,100)+pit(1020,445,150,100)
def wall(x,w,y1,h):
    s=R(x,y1,w,22,0,'#0a0709',e='opacity=".5"')+R(x,-10,w,y1-h+10,0,'#5b4a50')+brick(x+10,0,w-20,max(1,y1-h-8),'#33272d',('#3b2f35','#41343a','#372b31'),50,24)+brick(x,y1-h,w,h)
    return s+''.join(R(q,y1-h-12,26,20,0,'#6d5a5f',K,1.8)+R(q,y1-h+2,26,7,0,'#33262c') for q in range(x+6,x+w-20,44))
slit=lambda x,y: R(x-7,y-20,14,40,7,'#0b1a1f','#1a1217',3)+R(x-3,y-14,6,28,3,'#5fd8cc')+E(x,y,30,40,'url(#gc)',e='opacity=".55"')
ban=lambda x,y: P(f'M{x-24} {y}h48v72l-24 -14l-24 14Z','#6e2a25',K,2)+R(x-28,y-5,56,7,1,'#a87a2a',K,1.5)+G(x,y+30,.34,P(crown,'#d9b25a')+R(-46,26,92,12,0,'#d9b25a'))
def tower(x,y1,w=120,h=140): return R(x-6,y1,w+20,20,0,'#0a0709',e='opacity=".5"')+R(x,y1-h-70,w,70,0,'#6d5a5f',K,2.5)+R(x+14,y1-h-58,w-28,48,0,'#33272d',K,2)+brick(x,y1-h,w,h)+R(x,y1-h,w,h,0,'none',K,2.5)+''.join(R(q,y1-h-10,20,20,0,'#7a666b',K,1.8) for q in range(x,x+w-10,33))+slit(x+w//2,y1-h//2)
torch=lambda x,y: R(x-3,y,6,18,1,'#2a1c14',K,1)+E(x,y-6,34,34,'url(#go)')+G(x,y+2,.8,P('M0 -24C8 -13 11 -7 7 0C4 5 -5 5 -8 0C-11 -7 -5 -9 -5 -14C-2 -13 1 -17 0 -24Z','#ff7a2a')+P('M0 -13C4 -7 5 -4 3 0C1 3 -3 3 -4 0Z','#ffd45a'))
o+=wall(0,580,220,116)+wall(1020,580,220,116)+tower(570,236)+tower(910,236)+tower(0,236)+tower(1480,236)
for x in(220,390,1210,1380): o+=ban(x,128)
for x in(165,305,475,1125,1295,1450): o+=torch(x,160)+lamp(x,235,r=90,op=.3)
o+=slit(530,168)+slit(1066,168)
# drain grates in the wall
for y1 in(836,):
    for x in(0,960): o+=R(x-8,y1-10,656,W,0,'#0a0709',e='opacity=".5"')+R(x,y1,640,170,0,'#5b4a50')+brick(x+10,y1+16,620,160,'#33272d',('#3b2f35','#41343a','#372b31'),50,24)+''.join(R(q,y1-10,26,24,0,'#7a666b',K,1.8) for q in range(x+6,x+620,44))
for x in(90,430,1130,1430): o+=E(x+20,920,64,48,'#4a3b41',K,3)+E(x+20,916,50,36,'#1a1217')+E(x+20,916,60,48,'url(#gc)',e='opacity=".7"')+S(f'M{x-22} 916h84M{x+20} 884v64M{x-2} 888v56M{x+42} 888v56','#6d5a5f',4)
n,d=noise(.06,.02,.06,.5); open(HERE+'/map_citadel.html','w').write(page(W,H,o+n,d))
# -- deep line: an old metro station under everything
rn=random.Random(59); TL=('#5a5872','#535169','#625f7b','#4d4b62'); CR=('#b9ad93','#c4b89d','#ada188','#beb297')
o=R(0,0,W,H,0,'#3f3d52')+brick(0,0,W,H,'#3b394d',TL,64,46)
o+=R(700,0,200,H,0,'#2c2a3a',e='opacity=".3"')
for y in(236,): o+=R(0,y,W,30,0,'#2c2a3a',e='opacity=".4"')
def bed(y):   # one track, level with the platform
    s=R(0,y-38,W,76,0,'#26242f')+R(0,y-42,W,6,0,'#d9b45a')+R(0,y+37,W,6,0,'#d9b45a')+''.join(R(x,y-26,13,52,1,rn.choice(('#4b3f3a','#41362f','#54463d')),K,.8) for x in range(2,W,30))
    s+=''.join(P(f'M{rn.randint(0,W)} {rn.randint(y-34,y+34)}l4 -3l4 3l-4 3Z',rn.choice(('#5b5566','#3a3645','#6b6474'))) for _ in range(420))
    return s+''.join(R(0,y+q+3,W,4,0,'#121018',e='opacity=".6"')+R(0,y+q-2,W,5,0,'#7d7890')+R(0,y+q-2,W,1.8,0,'#d8d3ea') for q in(-15,15))+R(0,y-2,W,3,0,'#ffe45a',e='opacity=".35"')
o+=bed(470)+bed(590)
for y in(470,590):
    for x in range(706,890,26): o+=R(x,y-40,22,80,1,'#8d7350',K,1.2)+S(f'M{x+5} {y-36}v72M{x+15} {y-34}v68','#6b5539',1)
    for q in(-15,15): o+=R(700,y+q-2,200,4,0,'#a59fbc')
for x in range(0,W,40):
    for y in(418,642): o+=R(x+3,y-3,18,6,1,'#c9bfa6',e='opacity=".45"')
o+=E(800,320,120,58,'none','#d9b45a',4,'opacity=".5"')+txt(800,341,58,'9','#d9b45a').replace('<text','<text opacity=".6"')
o+=E(800,740,120,58,'none','#d9b45a',4,'opacity=".5"')+txt(800,761,58,'9','#d9b45a').replace('<text','<text opacity=".6"')
o+=stains(44,'#1f1d2a',.4)+stains(10,'#5a4a2a',.3)+cracks(46,'#2a2836')+bits(200,('#8a84a0','#2f2d3d','#c9bfa6'))
for _ in range(60): x,y=rn.randint(10,1580),rn.choice((rn.randint(250,410),rn.randint(660,820))); o+=G(x,y,1,f'<g transform="rotate({rn.randint(0,180)})">'+R(0,0,13,8,0,rn.choice(('#e4dccb','#d2c7a8','#c98f5a')),e='opacity=".75"')+'</g>')
def tiles(x,w,y1,h,signs=()):
    s=R(x,y1,w,20,0,'#15131d',e='opacity=".5"')+R(x,-10,w,y1-h+10,0,'#34324a')+S(''.join(f'M{q} 0V{y1-h}' for q in range(x+24,x+w,48)),'#292739',3)+brick(x,y1-h,w,h,'#7f755f',CR,26,13)+R(x,y1-h,w,14,0,'#4b3b5e',K,1.5)+R(x,y1-34,w,12,0,'#4b3b5e')+R(x,y1-10,w,10,0,'#6b6480',K,1.5)
    for q in signs: s+=R(q-62,y1-h+30,124,30,3,'#2a2440',K,2.5)+R(q-58,y1-h+34,116,22,2,'none','#d9b45a',1.6)+txt(q,y1-h+52,17,'LINE NINE','#ffe9a6')
    return s
def tunnel(x,y1,w=120,l='gi'): return P(f'M{x} {y1}V{y1-70}Q{x+w/2} {y1-128} {x+w} {y1-70}V{y1}Z','#0d0b14','#8a80a5',7)+E(x+w/2,y1-34,42,34,f'url(#{l})',e='opacity=".8"')
def poster(x,y,c,t): return R(x,y,40,52,1,'#e4dccb',K,1.8)+R(x+4,y+4,32,30,0,c)+txt(x+20,y+46,8,t,'#2a2440')
def clock(x,y): return E(x,y,19,19,'#e4dccb',K,3.5)+S(f'M{x} {y}V{y-12}M{x} {y}L{x+8} {y+5}',K,2.6)+E(x,y,2.4,2.4,'#c8432a')
o+=tiles(0,570,226,124,(300,))+tiles(1030,570,226,124,(1310,))+tiles(570,120,236,150)+tiles(910,120,236,150)
o+=tunnel(60,226)+tunnel(1420,226)+clock(630,130)+clock(970,130)+poster(420,140,'#b5392a','VISIT')+poster(478,140,'#4c8f8d','PIER')+poster(1070,140,'#c0943f','MILK')+poster(1128,140,'#6a5583','QUIET')
for x in(212,392,1212,1396): o+=R(x-3,150,6,16,1,'#2a2440',K,1)+E(x,146,8,8,'#ffe9a6',K,1.6)+E(x,150,46,46,'url(#go)',e='opacity=".7"')+lamp(x,262,r=120,op=.4)
o+=roof(0,640,836,'#8a80a5','#3c3950',''.join(R(x,870,130,86,3,'#2a2838',K,2)+S(''.join(f'M{x+14+i*17} 874v78' for i in range(7)),'#6b6480',4) for x in(60,260,450)))
o+=roof(960,640,836,'#8a80a5','#3c3950',''.join(R(x,870,130,86,3,'#2a2838',K,2)+S(''.join(f'M{x+14+i*17} 874v78' for i in range(7)),'#6b6480',4) for x in(1000,1200,1400)))
o+=lamp(800,120,op=.35)+lamp(800,530,'gi',240,.2)+lamp(300,700,op=.22)+lamp(1300,700,op=.22)
n,d=noise(.05,.04,.1,.5); open(HERE+'/map_deepline.html','w').write(page(W,H,o+n,d))
print('height',HT)
if 'render' in sys.argv:
    S_=os.path.join(HERE,'../../concept/shoot.mjs'); A=HERE+'/../art/'
    ps=[subprocess.Popen(['node',S_,f'file://{HERE}/pack_maps.html',A,'680',str(HT),'3','clear:','wait:700','shot:pack_maps'])]
    ps+=[subprocess.Popen(['node',S_,f'file://{HERE}/{m}.html',A,'1600','1000','2','wait:2500',f'shot:{m}']) for m in('map_railyard','map_harbour','map_citadel','map_deepline')]
    for p in ps: p.wait()
