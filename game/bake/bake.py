"""python3 game/bake/bake.py -> writes the bake pages; bake.sh renders them into game/art. Reuses concept/topdown.py and concept/page/ui.js."""
import sys,os,json,random,math
HERE=os.path.dirname(os.path.abspath(__file__)); C=os.path.join(HERE,'..','..','concept'); sys.path.insert(0,C); sys.dont_write_bytecode=True
from topdown import *
import topdown as td
GUN['none']=''
Z=3
def foreman(step):
    dk,b,l='#332c2a','#6d5b50','#8a7566'; o='#e07a24'
    c=S('M20 -14C40 -10 38 -30 50 -24','#a3746a',4)+S(f'M-9 -18L{-13-step} -2M12 -18L{16+step} -2',dk,12)+S(f'M{-19-step} -2H{-9-step}M{10+step} -2H{20+step}','#1b2326',5)
    c+=P('M-23 -16Q-32 -46 -10 -60Q22 -66 30 -36Q31 -18 23 -14Z',b)+P('M-20 -17L-21 -46Q-6 -58 14 -54L22 -16Z',o)+P('M-21 -34L20 -39V-33L-21 -28Z','#ffe07a')+P('M-3 -54L4 -55L5 -16H-1Z','#7e3f12')+R(-21,-20,43,5,0,'#1b2020')+R(-5,-21,9,7,1,'#d99a2c')
    c+=E(10,-68,7,8,l)+E(10,-67,4,5,'#a3746a')+P('M12 -56Q10 -72 -8 -70L-32 -57Q-33 -49 -24 -49Q6 -46 12 -56Z',b)+E(-31,-56,3,2.6,'#2a1c1a')+P('M-19 -64L-7 -61Q-10 -55 -15 -57Z','#ff5a2a')+P('M-27 -50L-24 -43L-20 -49Z','#efe6cc')
    c+=P('M-16 -68Q-15 -86 3 -86Q19 -85 18 -66Q0 -73 -16 -68Z','#eeb42e')+P('M-22 -67Q0 -76 20 -65L19 -61Q0 -71 -21 -63Z','#b57e14')+R(-3,-87,5,15,2,'#ffd76a')
    return c+S('M-18 -42L-32 -30',b,11)+E(-33,-28,7,7,l)
def ball(): return E(0,0,17,17,'#353f43',K,2)+E(3,-4,11,10,'#566469')+E(6,-8,4,3,'#9aa8aa')+S('M-14 6Q0 14 13 8','#1b2326',2)
def bx(w,d,h,top,front,extra=''): return P(f'M{w-2} 0h14l6 {-d*.5:.0f}v{-d*.5:.0f}h-20Z',K,x='opacity=".3"')+R(0,-h,w,h,0,front)+R(0,-h-d,w,d,0,top)+S(f'M0 {-h}H{w}','#ffffff',1,'opacity=".18"')+extra
def carb(c,dk,w=118):
    wh=''.join(E(x,-3,11,8,'#12181a')+E(x,-3,5,3.6,'#6d7a7c') for x in(24,w-24))
    return P(f'M4 2H{w+12}L{w+18} -30H{w}Z',K,x='opacity=".32"')+wh+P(f'M0 -8V-22Q0 -46 8 -48H{w-8}Q{w} -46 {w} -22V-8Z',dk)+P(f'M3 -24Q3 -46 10 -48H{w-10}Q{w-3} -46 {w-3} -24Z',c)+P(f'M28 -28L36 -58H{w-34}L{w-24} -28Z','#18242a')+P(f'M36 -58H{w-34}L{w-36} -44H38Z',c)+S(f'M{w*.52:.0f} -58V-28',dk,3)+R(2,-20,9,5,1,'#ffd98a')+R(w-11,-20,9,5,1,'#c8432a')+S(f'M40 -40L52 -31M{w-50} -41L{w-42} -30','#7d9aa3',1.4,'opacity=".6"')
def crate(w=34,d=20,h=26): return bx(w,d,h,'#93714c','#6b5033',S(f'M2 -2L{w-2} {-h+2}M2 {-h+2}L{w-2} -2','#4a3521',3)+R(1.5,-h+1.5,w-3,h-3,0,'none','#4a3521',3)+S(f'M{w/3:.0f} {-h}V{-h-d}M{2*w/3:.0f} {-h}V{-h-d}','#6b5033',1.5))
S3=[]
def add(n,w,h,ax,ay,c,f=''): S3.append((n,w,h,ax,ay,c,f))
for n,k in(('rook','Rook'),('boulder','Boulder')):
    a=SQ[k]
    for i,s in enumerate((-3,0,3)): add(f'{n}_{i}',52,60,26,55,cat(*a[:4],'none',0,s),'cat')
    add(f'{n}_gun',48,28,18,14,GUN[a[4]]+E(-1,2,2.6,2.6,FUR[a[0]][0]),'cat')
for n,k,w,h,ax in(('runner','run',52,34,24),('trooper','gun',48,46,25),('shield','shield',50,46,26)):
    for i,s in enumerate((-3,0,3)): add(f'{n}_{i}',w,h,ax,h-5,rat(k,s),'rat')
for i,s in enumerate((-4,0,4)): add(f'foreman_{i}',98,100,44,95,foreman(s),'cat')
add('ball',44,44,22,22,ball(),'cat')
add('car_red',146,68,4,60,carb('#84503d','#57331f')); add('car_teal',146,68,4,60,carb('#5b7072','#3b4c4e'))
add('barrier',100,40,4,34,bx(74,12,20,'#9a9f95','#6d736e',P('M6 -4l8 -12h10l-8 12ZM30 -4l8 -12h10l-8 12ZM54 -4l8 -12h10l-8 12Z','#c98f2c')))
add('crate',56,56,4,50,crate()); add('crates',84,84,4,78,G(0,0,1,crate())+G(30,2,1,crate(38,22,30))+G(12,-30,1,crate(28,16,22)))
for n,p,c,d in(('scrap','M-6 0l3 -7h6l3 7l-6 4Z','#ffcb3d','#a87814'),): add(n,20,18,10,11,P(p,c,K,1.4)+P('M-6 0L6 0L0 4Z',d))
add('burst',72,72,36,36,P(star(33,17,9),'#ff7a2a')+P(star(23,12,8),'#ffcf5a')+P(star(12,6,7),'#fff'))
add('muzzle',30,30,15,15,P(star(13,5,7),'#fff3c4')+P(star(7,3,6),'#fff'))
add('glow_fire',64,64,32,32,E(0,0,32,32,'url(#go)')); add('glow_rift',64,64,32,32,E(0,0,32,32,'url(#gc)')); add('smoke',30,30,15,15,E(0,0,13,13,'#8b918c',e='opacity=".55"')+E(3,-3,8,8,'#aab0a8',e='opacity=".5"'))
add('flame',24,30,12,26,P('M0 -24C8 -13 11 -7 7 0C4 5 -5 5 -8 0C-11 -7 -5 -9 -5 -14C-2 -13 1 -17 0 -24Z','#ff7a2a')+P('M0 -13C4 -7 5 -4 3 0C1 3 -3 3 -4 0C-5 -4 -1 -6 0 -13Z','#ffd45a'))
add('shadow',64,28,32,14,E(0,0,30,12,'#070b0c',e='opacity=".5"'))
man={}; x=y=row=0; body=''; W0=680
for n,w,h,ax,ay,c,f in S3:
    if x+w+2>W0: x=0; y+=row+2; row=0
    man[n]=[x*Z,y*Z,w*Z,h*Z,ax,ay]; body+=f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}"><g {"filter=%surl(#%s)%s"%(chr(34),f,chr(34)) if f else ""}>{c}</g></svg>'; x+=w+2; row=max(row,h)
HT=y+row+2
def page(w,h,s,defs=True,bg=''): return f'<!DOCTYPE html><body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="display:block"><defs>{td.D if defs else ""}</defs>{s}</svg>'
open(HERE+'/sprites.html','w').write(page(W0,HT,body)); json.dump(man,open(HERE+'/../art/sprites.json','w'))
# ---- the street, 1600 x 1000
MW,MH=1600,1000; rn=random.Random(4); o=R(0,0,MW,MH,0,'#6b7371')
for px in range(0,MW,80): o+=S(f'M{px} 0V{MH}','#5b6361',1.2)
for py in range(0,MH,50): o+=S(f'M0 {py}H{MW}','#5b6361',1.2)
o+=R(0,392,MW,256,0,'#474f50')+R(684,0,232,MH,0,'#474f50')
for a in(384,650): o+=R(0,a,684,8,0,'#8a928d')+R(916,a,684,8,0,'#8a928d')
for a in(676,916): o+=R(a,0,8,392,0,'#8a928d')+R(a,650,8,350,0,'#8a928d')
for u in range(-20,1600,96):
    if not 620<u<960: o+=R(u,517,52,6,0,'#a89d80',e='opacity=".7"')
for v in list(range(0,330,70))+list(range(720,1000,70)): o+=R(797,v,6,40,0,'#a89d80',e='opacity=".7"')
for i in range(8): o+=''.join(R(698+i*27,q,15,34,0,'#8f938b',e='opacity=".55"') for q in(346,662))+''.join(R(q,404+i*30,38,16,0,'#8f938b',e='opacity=".55"') for q in(634,928))
o+=R(150,250,300,150,0,'#5a6261')+''.join(R(150+i*150,256,4,136,0,'#c98f2c',e='opacity=".6"') for i in range(3))
for _ in range(80):
    x,y=rn.randint(0,MW),rn.randint(200,960); d=f'M{x} {y}'
    for _ in range(4): x+=rn.randint(6,20); y+=rn.randint(-7,7); d+=f'L{x} {y}'
    o+=S(d,'#293134',1.3)
for _ in range(40): o+=E(rn.randint(20,1580),rn.randint(220,960),rn.randint(12,36),rn.randint(5,13),'#2b3336',e='opacity=".4"')
for _ in range(240):
    x,y=rn.randint(0,MW),rn.randint(200,990); o+=P(f'M{x} {y}l{rn.randint(2,6)} -{rn.randint(1,4)}l3 3l-4 3Z',rn.choice(('#7f8783','#39423f','#8d8574')))
for x,y in((560,470),(1010,590),(800,840)): o+=E(x,y,15,8,'#2a3234','#6d7775',2)+S(f'M{x-9} {y}H{x+9}M{x-7} {y-3}H{x+7}M{x-7} {y+3}H{x+7}','#6d7775',1.2)
def bld(x,w,y1,h,top,front,win,sign=''):
    s=P(f'M{x} {y1}H{x+w}l0 16H{x}Z',K,x='opacity=".35"')+R(x,-10,w,y1-h+10,0,top)+R(x+8,-10,w-16,max(0,y1-h-2),0,'#000',e='opacity=".1"')+R(x,y1-h,w,h,0,front)+R(x,y1-h,w,6,0,'#fff',e='opacity=".12"')
    if win:
        for i in range(int((w-20)//52)): s+=''.join(R(x+18+i*52,y1-h+16+j*42,28,25,1,'#1b2529')+S(f'M{x+18+i*52} {y1-h+16+j*42+25}h28','#8a928d',2,'opacity=".5"') for j in range(int((h-20)//42)))
    return s+sign
door=lambda x: R(x,152,112,92,2,'#2a3336',K,2)+''.join(S(f'M{x+3} {q}h106','#4b585b',2.4) for q in range(164,244,13))+R(x+36,176,16,11,1,'#ffcf7a',e='opacity=".85"')+R(x+60,176,16,11,1,'#ffcf7a',e='opacity=".85"')
o+=bld(0,140,238,96,'#6d6660','#58504b',1)
o+=bld(140,320,246,128,'#7a4234','#8a3f2d',0,door(170)+door(318)+R(140,128,320,14,0,'#e6dcc6')+E(300,137,21,21,'#26373a','#e6dcc6',4)+f'<text x="300" y="147" font-size="29" text-anchor="middle" fill="#e6dcc6" font-weight="700" font-family="Saira Condensed, Arial Narrow, Arial">9</text>')
o+=bld(460,160,236,84,'#6e7774','#535c5a',1)+bld(980,250,240,104,'#737b7a','#59615f',1)+bld(1230,380,232,90,'#6d6660','#58504b',1)
def roof(x,w,y): return P(f'M{x-6} {y-34}H{x+w+6}V{MH}H{x-6}Z',K,x='opacity=".3"')+R(x,y-30,w,MH-y+30,0,'#59625f')+R(x+9,y-21,w-18,MH-y+30,0,'#4a5351')+''.join(R(x+rn.randint(30,w-70),y+rn.randint(0,60),42,28,2,'#6f7975',K,1.5)+S(f'M0 0','#000',1) for _ in range(3))
o+=roof(0,560,840)+roof(1040,560,840)
o+=R(0,0,MW,MH,0,'#000',e='filter="url(#n)" opacity=".5"')
open(HERE+'/street.html','w').write('<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Saira+Condensed:wght@700&display=swap">'+page(MW,MH,o))
json.dump(dict(w=W0,h=HT),open(HERE+'/size.json','w')); print('sprites',len(man),W0*Z,HT*Z)
