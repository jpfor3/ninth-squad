"""python3 pack_arsenal.py -> pack_arsenal.html and ../art/pack_arsenal.json (guns in hand, traps on the ground, item icons)."""
import sys,os,json
HERE=os.path.dirname(os.path.abspath(__file__)); C=os.path.join(HERE,'..','..','concept'); sys.path.insert(0,C); sys.dont_write_bytecode=True
from topdown import *
import topdown as td
Z=3; S3=[]; items={}
for n in('items','items2','items3'): items.update(json.load(open(f'{C}/art/{n}.json')))
def add(n,w,h,ax,ay,c,f='',vb=None): S3.append((n,w,h,ax,ay,c,f,vb))
paw=E(-1,2,2.6,2.6,'#56616a')
guns={'pistols':P('M-3 3L1 3L0 10H-4Z','#6b4128')+R(-3,-1,17,5,1,'#8d999c')+R(3,2,9,2,0,'#3b464a')+P('M2 -6L6 -6L5 -1H1Z','#6b4128')+R(1,-9,16,4,1,'#aab5b6'),
'smg':R(-11,-2,8,3,0,'#3b464a')+R(-6,-4,17,7,1,'#4b585d')+R(10,-2,10,3,0,'#8d999c')+P('M3 3H7L9 12H5Z','#2b3539')+R(-2,-3,8,2,0,'#d99a2c'),
'railgun':R(-11,-4,18,7,1,'#3b484d')+R(5,-5,24,3,0,'#aab5b6')+R(5,1,24,3,0,'#6f7d82')+R(7,-2,20,2.6,0,'#7ff5e6')+R(-7,-6,8,3,1,'#c98f2c'),
'sprayer':E(-7,2,6,7,'#6f7c3e')+R(-4,-3,19,5,1,'#4b585d')+P('M15 -5L22 -7V6L15 3Z','#8d999c')+E(-7,1,3,3.5,'#a6e04a')+S('M-3 5Q4 10 9 2','#2b3539',2),
'nailer':R(-8,-4,20,7,1,'#c98f2c')+R(11,-3,8,5,0,'#8d999c')+P('M0 3H7L10 11H3Z','#3b464a')+R(18,-1,6,1.6,0,'#dfe6e4')+R(-6,-3,6,2,0,'#6b4a16')}
for k,v in guns.items(): add('hand_'+k,50,30,18,15,v+paw,'cat')
def chz(i):
    return P('M-15 -2L-3 -15L16 -8V3L-14 8Z','#f0b429')+P('M-15 -2L-3 -15L16 -8Z','#ffd76a')+P('M-15 -2L16 -8V3L-14 8Z','#d9901f')+E(-7,3,2.4,2,'#8a5510')+E(6,-2,2.8,2.2,'#8a5510')+E(0,-9,2.6,1.6,'#d9901f')+R(-3,-19,6,6,1,'#3b464a')+E(0,-20,2.4,2.4,('#c8432a','#ff7a2a','#ffe07a')[i])
for i in range(3): add(f'cheese_{i}',44,40,22,28,chz(i),'cat')
add('t_post',28,52,14,46,E(0,0,10,5,'#2b3539')+R(-4,-26,8,26,1,'#4b585d')+R(-5,-20,10,3,0,'#c98f2c')+R(-5,-12,10,3,0,'#c98f2c')+R(-3,-34,6,9,1,'#8d999c')+E(0,-36,5,5,'#7ff5e6')+E(-1,-38,1.8,1.8,'#ffffff'),'cat')
add('t_lid',44,44,22,22,P(star(18,14,14),'#aab5b6')+E(0,0,12,12,'#6f7d82')+E(0,0,8,8,'#8d999c')+S('M-6 -5Q0 -9 6 -5','#e6ecea',1.6)+P('M-3 -3H5L2 6Z','#c8432a'),'cat')
add('t_glue',96,70,48,35,P('M-40 -14L-6 -26L36 -17L42 8L8 26L-36 15Z','#6b4f2a')+P('M-34 -10Q-22 -24 0 -19Q28 -20 33 -3Q38 13 10 19Q-22 22 -33 8Z','#d9a441')+P('M-24 -7Q-10 -17 8 -13L-8 -4Z','#ffe0a0')+E(16,5,6,3,'#a87814')+E(-12,8,4,2,'#a87814'),'cat')
add('t_cage',52,64,26,50,E(0,0,21,9,'#2b3539')+''.join(S(f'M{x} {y}V{-30+y*.4:.0f}','#8d999c',2.6) for x,y in((-19,0),(-12,6),(-4,8),(4,8),(12,6),(19,0)))+P('M-21 -30Q0 -44 21 -30Q0 -21 -21 -30Z','#566469')+R(-5,-42,10,5,1,'#c98f2c'),'cat')
for n in ['gun_pistols','gun_smg','gun_railgun','gun_sprayer','gun_nailer','gun_shotgun','gun_launcher','trap_snap','trap_glue','trap_nails','trap_cheese','trap_shock','trap_saw','trap_cage','el_frost','el_storm','el_venom','el_gravity','el_light']: add(n,64,64,0,0,items[n],'','0 0 160 160')
man={}; x=y=row=0; body=''; W0=680
for n,w,h,ax,ay,c,f,vb in S3:
    if x+w+2>W0: x=0; y+=row+2; row=0
    man[n]=[x*Z,y*Z,w*Z,h*Z,ax,ay]; fx=f'filter="url(#{f})"' if f else ''
    body+=f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{vb or f"{-ax} {-ay} {w} {h}"}"><g {fx}>{c}</g></svg>'; x+=w+2; row=max(row,h)
HT=y+row+2
open(HERE+'/pack_arsenal.html','w').write(f'<!DOCTYPE html><style>body{{margin:0;overflow:hidden;background:transparent}}</style><body><svg xmlns="http://www.w3.org/2000/svg" width="{W0}" height="{HT}" viewBox="0 0 {W0} {HT}" style="display:block"><defs>{td.D}</defs>{body}</svg>')
json.dump(man,open(HERE+'/../art/pack_arsenal.json','w')); print(HT)
