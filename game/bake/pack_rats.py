"""python3 bake/pack_rats.py -> pack_rats.html + ../art/pack_rats.json (walk frames of the seven extra rats, facing left)."""
import sys,os,json
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','..','concept')); sys.dont_write_bytecode=True
from topdown import P,S,E,R,D,rat
Z=3; dk,b,l,pk='#3c3633','#6a5f58','#857870','#a3746a'
def up(s,coat,belt='#1b2020'):   # upright body like the trooper
    return S('M6 -7C15 -4 14 -13 20 -10',pk,1.8)+S(f'M-2 -10L{-4-s} 0M4 -10L{6+s} 0',dk,4)+P('M-6 -8L-7 -21Q0 -25 7 -21L6 -8Z',coat)+R(-6,-12,12,2,0,belt)
def head(): return E(6,-30,3.6,4.2,l)+E(6,-30,1.8,2.3,pk)+P('M7 -27Q5 -33 -3 -31L-13 -25Q-13 -22 -9 -22Q5 -21 7 -27Z',b)+E(-5,-27,1.7,1.5,'#ff5a2a')
def spitter(s):
    c=S('M10 -7C19 -4 18 -13 24 -10',pk,1.8)+S(f'M-3 -9L{-5-s} 0M6 -9L{8+s} 0',dk,4.4)
    c+=P('M-7 -7Q-12 -20 -2 -24Q12 -26 13 -13Q13 -7 8 -6Z','#59634a')+R(4,-31,10,17,4,'#8a9a2c')+R(6,-28,3,11,1.5,'#d6ee6a')+R(6,-33,6,3,1,'#7d898c')
    return c+E(4,-32,3.4,4,l)+P('M5 -28Q3 -34 -5 -32L-14 -26Q-14 -22 -9 -21Q4 -20 5 -28Z',b)+E(-7,-20,6,4.6,'#a8c23a')+E(-9,-21,2,1.5,'#e6f59a')+E(-6,-28,1.7,1.5,'#ff5a2a')+S('M4 -20Q0 -14 -5 -17','#2b3438',2)
def medic(s):
    c=up(s,'#cfcab8')+R(4,-22,9,11,1.5,'#8f2f26')+P('M7 -20H10V-18H12V-15H10V-13H7V-15H5V-18H7Z','#efe6cc')
    return c+head()+P('M-5 -30Q-4 -37 2 -37Q8 -36 8 -29Z','#cfcab8')+P('M0 -36H3V-34H5V-31.500H3V-30H0V-31.500H-2V-34H0Z','#c8432a')+S('M-3 -18L-13 -16',b,3.4)+R(-20,-18,8,4,1,'#9be36a')+S('M-20 -16H-24','#aab5b6',1.4)
def sparker(s):
    c=up(s,'#4d5a60')+R(4,-24,8,14,1,'#2f383a')+S('M8 -24V-41','#8d999c',2)+S('M5 -29H11M5 -32.500H11M5 -36H11','#d08a35',2)+E(8,-42,3.6,3.6,'#ffd84a')+E(7.5,-42.5,1.6,1.6,'#fff8d0')
    return c+head()+R(-9,-29.500,7,4.500,1.5,'#1b2020')+E(-6,-27.300,1.9,1.5,'#ffd84a')+S('M-3 -18L-13 -17',b,3.4)+S('M-13 -20L-18 -22M-13 -15L-18 -14','#d08a35',2)+S('M-18 -22L-16 -19L-20 -17L-18 -14','#ffd84a',1.3)
def thief(s):
    c=S('M8 -6C17 -3 17 -12 24 -8',pk,1.8)+S(f'M6 -6L{10+s} 0M-3 -6L{-7-s} 0',dk,3.2)
    c+=P('M12 -4Q13 -16 2 -18Q-7 -18 -10 -13L-18 -8Q-18 -4 -14 -4Q2 -2 12 -4Z',b)+E(8,-20,9,8,'#7a5c38')+P('M0 -24Q3 -30 9 -28L6 -22Z','#5a4226')+S('M3 -25L10 -24','#d9b36a',1.6)+R(8,-21,5,5,0,'#94703f')
    return c+E(-3,-18,3.6,4,l)+E(-3,-18,1.8,2.3,pk)+P('M-14 -11L-6 -16L-3 -11L-11 -8Z','#1b2020')+E(-9,-11.5,1.8,1.4,'#ff5a2a')+P('M-4 -11Q4 -9 5 -4L-3 -5Z','#8f2f26')+P('M-15 -5L-14 -2L-12 -5Z','#efe6cc')
def sniper(s):
    c=S('M6 -7C15 -4 14 -13 20 -10',pk,1.8)+S(f'M-2 -10L{-4-s} 0M4 -10L{6+s} 0',dk,4)+P('M-7 -6L-8 -21Q0 -27 9 -21L12 -5L7 -8L3 -4L-2 -8Z','#4b5340')+P('M2 -20L9 -18L10 -10L4 -12Z','#667052')
    c+=head()+P('M-7 -30Q-6 -39 3 -38Q11 -36 10 -24L4 -23Q6 -30 -2 -31Z','#4b5340')
    return c+R(-32,-18,34,2.2,0,'#7d898c')+R(-35,-19,5,4.2,1,'#2b3438')+R(-10,-19,14,5,1,'#5c4630')+R(-12,-23,11,3.4,1,'#2b3438')+E(-12.5,-21.300,1.4,1.8,'#ff5a2a')+S('M-22 -16L-25 -11','#2b3438',1.6)
# name: draw, width, height, anchor x, anchor y, stride
A={'bomber':(lambda s:rat('bomb',s),52,42,24,37,3),'spitter':(spitter,54,46,25,41,3),'brute':(lambda s:rat('brute',s),100,72,52,66,4),
   'medic':(medic,56,48,30,43,3),'sparker':(sparker,54,56,28,51,3),'thief':(thief,56,42,25,37,4),'sniper':(sniper,68,50,42,45,3)}
x=y=row=0; man={}; body=''
for k,(f,w,h,ax,ay,st) in A.items():
    for i,s in enumerate((-st,0,st)):
        if x+w>680: x=0; y+=row+2; row=0
        body+=f'<g transform="translate({x+ax} {y+ay})"><g filter="url(#rat)">{f(s)}</g></g>'; man[f'{k}_{i}']=[x*Z,y*Z,w*Z,h*Z,ax,ay]; x+=w+2; row=max(row,h)
H=y+row
open(HERE+'/pack_rats.html','w').write(f'<!DOCTYPE html><style>html,body{{margin:0;overflow:hidden;background:transparent}}svg{{display:block}}</style><svg xmlns="http://www.w3.org/2000/svg" width="680" height="{H}" viewBox="0 0 680 {H}"><defs>{D}</defs>{body}</svg>')
json.dump(man,open(HERE+'/../art/pack_rats.json','w')); print(H)
