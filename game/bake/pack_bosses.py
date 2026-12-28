"""python3 bake/pack_bosses.py -> pack_bosses.html + art/pack_bosses.json: Iron Colossus and Brood Mother."""
import sys,os,json
HERE=os.path.dirname(os.path.abspath(__file__)); C=os.path.join(HERE,'..','..','concept'); sys.path.insert(0,C); sys.dont_write_bytecode=True
from topdown import *
import topdown as td
Z=3; S3=[]
def add(n,w,h,ax,ay,c,f='rat'): S3.append((n,w,h,ax,ay,c,f))
def colossus(s):
    """walker, faces left; the four plates are separate sprites so the game can take them off"""
    def leg(a,b,c,dx,dy,col,w=11):
        return S(f'M{a} -56L{b} {c}L{dx} {dy-6}',K,w+3)+S(f'M{a} -56L{b} {c}L{dx} {dy-6}',col,w)+S(f'M{b} {c}L{dx} {dy-8}','#899292',2.5)+E(b,c,7,7,'#2f383a')+E(b,c,3,3,'#aab5b6')+P(f'M{dx-12} {dy}L{dx-6} {dy-9}H{dx+6}L{dx+12} {dy}Z','#2f383a')+S(f'M{dx-10} {dy-1}H{dx+10}','#6d7a7c',1.5)
    u=lambda k:-4 if s*k>0 else 0
    c=leg(-22,-46,-58,-50+s,-22+u(1),'#3a4344')+leg(24,48,-58,52+s,-22+u(-1),'#3a4344')
    c+=R(18,-118,7,24,1,'#3a4344')+R(29,-114,7,22,1,'#3a4344')+R(17,-119,9,4,1,'#6d7a7c')+R(28,-115,9,4,1,'#6d7a7c')
    c+=P('M-40 -76L-32 -102L30 -104L44 -82L38 -50L20 -41H-26L-38 -52Z','#6a6b5e')+P('M-40 -76L-32 -102L30 -104L44 -82L18 -73H-22Z','#a7a48e')+P('M18 -73L44 -82L38 -50L20 -41Z','#484a43')
    c+=S('M-6 -99L-3 -74M28 -102L33 -79','#7f7d6c',1.5)+S('M24 -70L38 -75M24 -62L37 -67M23 -54L36 -59','#2b2f2c',2.4)
    c+=P('M-28 -98L-7 -99L-9 -83L-33 -81Z','#1b2529')+P('M-18 -82Q-26 -84 -27 -88Q-24 -96 -15 -95Q-10 -92 -10 -83Z','#7b6a60')+E(-13,-95,3.4,3.6,'#a3746a')+E(-21,-90,1.8,1.5,'#ff5a2a')+P('M-20 -97Q-14 -101 -9 -94L-10 -92Q-15 -95 -21 -94Z','#4a5444')+S('M-26 -96L-31 -84','#7d9aa3',1.6,'opacity=".7"')
    c+=P('M-15 -69L11 -71L13 -46L-12 -44Z','#1a1210',K,1.5)+E(-1,-57,10,10.5,'#c9531c')+E(-1,-57,8,8.5,'#ffb052')+E(-1,-57,4,4.5,'#fff0cc')+S('M-11 -57H9M-1 -67V-47','#1a1210',1.6)
    c+=leg(-14,-42,-32,-46-s,2+u(-1),'#566060')+leg(16,42,-32,46-s,2+u(1),'#566060')
    c+=P('M-31 -50L-10 -46L-10 -41H-26Z','#2b2f2c')+''.join(P(f'M{-28+i*8} -46.500l5 1l-3 4h-5Z','#d99a2c') for i in range(2))
    return c+G(-36,-70,1,R(-40,-6,40,12,2,'#6d7469',K,1.2)+R(-40,-6,40,4,1,'#8d9488')+R(-46,-9,9,18,2,'#2f383a')+R(-48,-5,3,10,1,'#ff7a2a')+E(0,0,10,10,'#454d4d',K,1.2)+E(0,0,4.5,4.5,'#aab5b6'),1,-14)
def plate(): return P('M-15 -12L10 -15L16 -8L14 11L-9 15L-16 7Z','#7d8482',K,1.8)+P('M-15 -12L10 -15L16 -8L-12 -4Z','#b4bab2')+P('M-12 1L14 -3L14 3L-12 7Z','#d99a2c')+S('M-7 6L-3 0.500M2 4L6 -1.500','#1b2326',3)+''.join(E(x,y,1.6,1.6,'#2f383a') for x,y in((-11,-9),(10,-11),(11,8),(-9,11)))
def scrap(): return P('M-15 -4L-5 -11L2 -7L13 -10L16 1L5 9L-8 7Z','#5b6361',K,1.8)+P('M-15 -4L-5 -11L2 -7L-4 -1Z','#8d9490')+P('M-2 1L12 -4L14 0L1 6Z','#d99a2c')
def brood(s):
    """bloated queen dragging a sac of eggs, faces left"""
    f,dk,l,sk='#6b5a52','#3d312d','#8b766a','#a3746a'
    leg=lambda x,d,y=0: S(f'M{x} {-20+y}Q{x-7+d} {-13+y} {x-3+d} {-3+y}',dk,9)+S(f'M{x-12+d} {-2+y}H{x-1+d}',sk,4)
    c=S(f'M44 -16C62 -10 {60+s} -28 {72+s} -22',sk,5)+leg(30,-s)+leg(-14,s,-2)
    c+=P('M-6 -14C-14 -44 2 -80 32 -78C62 -76 66 -34 52 -12C42 0 4 0 -6 -14Z','#8d5f58')+P('M2 -26C-4 -52 10 -76 32 -75C52 -73 58 -50 54 -34C40 -52 18 -50 2 -26Z','#b07d6f')
    c+=S('M6 -8C2 -30 10 -52 24 -66M24 -5C22 -26 30 -46 42 -60M40 -7C42 -20 48 -34 56 -42','#6a403d',1.8)
    for x,y,r in((16,-37,8),(33,-46,9),(29,-24,9),(46,-30,7.5),(14,-17,6),(44,-13,5.5),(26,-62,6)):
        c+=E(x,y,r,r*1.12,'#4b3a22')+E(x,y,r-1.4,r*1.12-1.4,'#c9b23e')+E(x-1,y-2,r*.55,r*.55,'#f0e58a')+S(f'M{x+1:.1f} {y+r*.2:.1f}q2 1 1 3','#5a4a1f',1.6)
    c+=P('M-32 -20Q-42 -52 -16 -66Q8 -70 14 -50Q18 -28 4 -10Q-16 -4 -32 -20Z',f)+P('M-34 -32Q-34 -58 -14 -65Q6 -68 12 -54Q-6 -58 -16 -48Q-26 -40 -34 -32Z',l)
    c+=P('M-28 -20Q-20 -34 -6 -30Q2 -22 -4 -11Q-18 -7 -28 -20Z','#a08474')+S('M-24 -19Q-15 -22 -5 -19M-21 -14Q-13 -17 -6 -14','#7a6055',1.4)
    c+=R(-7,-60,8,13,2,'#4b5a58',K,1.2,'transform="rotate(20 -3 -54)"')+S('M0 -49C8 -42 12 -44 17 -40','#4b5a58',4)+S('M1 -48C8 -42 12 -44 16 -40','#8fa09c',1.3)
    c+=E(-19,-78,8,9,f)+E(-19,-77,5,6,sk)+P('M-8 -60Q-10 -80 -28 -80Q-38 -78 -58 -60Q-60 -53 -52 -50Q-32 -45 -20 -46Q-9 -50 -8 -60Z',f)+P('M-12 -70Q-20 -80 -30 -79Q-40 -77 -58 -60Q-36 -67 -12 -70Z',l)
    c+=E(-57,-59,3.6,3,'#2a1c1a')+P('M-41 -70L-27 -67Q-31 -60 -37 -62Z','#ff5a2a')+E(-34,-66,1.6,1.6,'#ffe07a')+S('M-43 -72L-26 -69',dk,3)
    c+=P('M-52 -51Q-40 -44 -24 -47L-28 -39Q-40 -36 -48 -44Z','#3a1c1c')+P('M-51 -51L-49 -42L-45 -49ZM-42 -48L-39 -41L-36 -47Z','#efe6cc')+S('M-46 -42Q-47 -36 -46 -33','#b6e04a',2.6)+E(-46,-31,2,2.6,'#b6e04a')
    c+=P('M-32 -80L-31 -93L-25 -86L-21 -96L-16 -86L-9 -91L-10 -78Q-20 -83 -32 -80Z','#c98f2c',K,1.2)+E(-21,-85,2,2,'#c8432a')
    c+=leg(16,s*1.0+0,2)+leg(-22,-s,3)+S(f'M-18 -38Q-32 -34 {-38+s*.5} -25',dk,10)+S(f'M-18 -39Q-31 -36 {-37+s*.5} -27',f,7)+S(f'M{-39+s*.5} -25l-6 1M{-38+s*.5} -23l-4 4','#efe6cc',2)
    return c
def egg(k):
    c=E(0,-1,13,4,'#6a7a2a',e='opacity=".7"')+E(0,-12,10,13,'#c9b23e',K,1.6)+E(-2.5,-16,5.5,7,'#efe48c')+S('M6 -20Q10 -12 6 -4','#8f7a26',2)+S('M-9 -6Q-3 -10 0 -4M2 -14Q7 -13 8 -9','#a8862c',1.5)
    return c+(P('M-6 -17L-2 -12L-5 -8L1 -4L5 -9L3 -13L7 -18L1 -15Z','#3a2418')+E(-1,-11,1.5,1.3,'#ff5a2a')+E(3,-10,1.5,1.3,'#ff5a2a') if k else '')
for i,s in enumerate((-4,0,4)): add(f'colossus_{i}',172,132,94,125,colossus(s))
for i,s in enumerate((-4,0,4)): add(f'brood_{i}',146,108,65,102,brood(s))
add('col_plate',40,38,20,19,plate()); add('col_scrap',40,28,20,14,scrap())
add('brood_egg',32,34,16,29,egg(0)); add('brood_egg2',32,34,16,29,egg(1))
add('col_shell',16,30,8,15,P('M-5 -10H5V4Q4 11 0 13Q-4 11 -5 4Z','#6d7469',K,1.5)+P('M-5 1H5V4Q4 11 0 13Q-4 11 -5 4Z','#ff7a2a')+R(-6,-12,12,4,1,'#2f383a'))
add('acid',20,20,10,10,E(0,0,8,8,'#7ea32a',K,1.2)+E(-1,-1,5.5,5.5,'#b6e04a')+E(-2.5,-3,2,1.8,'#f1ffb4'))
man={}; x=y=row=0; body=''; W0=680
for n,w,h,ax,ay,c,f in S3:
    if x+w+2>W0: x=0; y+=row+2; row=0
    man[n]=[x*Z,y*Z,w*Z,h*Z,ax,ay]; body+=f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}"><g filter="url(#{f})">{c}</g></svg>'; x+=w+2; row=max(row,h)
HT=y+row+2
open(HERE+'/pack_bosses.html','w').write(f'<!DOCTYPE html><body style="margin:0;overflow:hidden;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="{W0}" height="{HT}" viewBox="0 0 {W0} {HT}" style="display:block"><defs>{td.D}</defs>{body}</svg>')
json.dump(man,open(HERE+'/../art/pack_bosses.json','w')); print(HT)
