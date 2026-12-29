"""python3 art/items4.py -> writes art/items4.json: the Trapper armour, drawn with the helpers from items.py."""
from items import *
CAN=tones('#8f7f45',.45,.4); STR=('#7a3c12','#e07b2a','#ffc27a'); YEL=('#94701c','#e8bd3c','#fff0a0')
def coil(x,y,w,n,dy=6):      # a spring seen from the side
    for i in range(n): ln(f'M{x-w} {y+i*dy+2}L{x+w} {y+i*dy-2}',K,6.4)
    for i in range(n): ln(f'M{x-w} {y+i*dy+2}L{x+w} {y+i*dy-2}','#c3cdcb',2.8)
def jaws(x,y,k=1,rot=0):     # an open toothed trap
    with at(x,y,rot,k):
        ln('M-24 0C-22 -23 22 -23 24 0',K,9); ln('M-24 0C-22 -23 22 -23 24 0','#849195',4.6)
        for t in(-15,-5,5,15): sh(PG(t-4,-13+abs(t)*.25,t+4,-13+abs(t)*.25,t,-1),STEEL,o=2,s=1.5,h=0)
        sh('M-28 -3H28V7H-28Z',GUN,o=2.8,s=3,h=1.4); dot(-24,2,2.6,'#c3cdcb',1.4); dot(24,2,2.6,'#c3cdcb',1.4)
@icon('armor_trapper_head')
def _():
    d='M24 66L22 18L56 32Q80 25 104 32L138 18L136 66Q144 98 124 120L106 138H54L36 120Q16 98 24 66Z'
    sh(d,CAN,o=3.4,s=12,h=2.8,inside=lambda:[fl('M34 52L32 32L51 41ZM126 52L128 32L109 41Z','#3f3718'),stitch('M58 34Q54 60 40 74M102 34Q106 60 120 74','#d8c88a',2)])
    o='M42 78Q80 60 118 78Q122 98 104 112Q80 122 56 112Q38 98 42 78Z'; fl(o,'#141b1f'); ln(o,K,7); ln(o,CAN[2],2.4)
    fl(E(62,92,8,6),'#ffb35a'); fl(E(98,92,8,6),'#ffb35a'); fl(E(62,92,3,5),K); fl(E(98,92,3,5),K)
    jaws(80,58,1.25); sh('M46 118Q80 134 114 118L110 138Q80 152 50 138Z',STR,o=3,s=5,h=2); ln('M70 124L66 144M94 124L90 145',STR[0],4)
@icon('armor_trapper_body')
def _():
    both(lambda:[sh('M-30 26L-48 34L-66 94L-46 101L-32 66Z',CAN,o=3.4,s=7,h=2.4),sh('M-68 84L-44 92L-48 106L-72 98Z',STR,s=4)])
    d='M46 26H114L120 80L132 146L86 138L80 120L74 138L28 146L40 80Z'
    sh(d,CAN,o=3.4,s=11,h=2.6,inside=lambda:[ln('M80 44V126',K,3.4),stitch('M36 134L74 127M86 127L124 134','#d8c88a',2)])
    sh('M50 26L66 20L80 40L94 20L110 26L100 58L80 48L60 58Z',HIDE,s=5,h=2.2)
    ln('M46 40L112 100',K,12); ln('M46 40L112 100',HIDE[1],7)
    sh('M40 98H120L122 111H38Z',HIDE,s=4); sh(R(71,95,18,19,3),BRASS,o=2.6,s=3,h=0)
    jaws(56,86,.72,-6); coil(105,70,8,4); sh(R(92,116,24,19,3),CAN,o=2.8,s=4,h=1.6); sh(R(44,116,24,19,3),CAN,o=2.8,s=4,h=1.6); ln('M44 123H68M92 123H116',CAN[0],2.6)
@icon('armor_trapper_paws')
def _():
    def f():
        sh(PAW,CAN,s=8,h=2.6,inside=toes)
        sh('M-27 -9Q0 -20 27 -9L23 12H-23Z',HIDE,o=2.8,s=5,h=2); stitch('M-20 -7Q0 -15 20 -7','#d8b98a',1.8)
        sh(CUFF,STR,s=6); coil(0,26,17,4,7)
    gloves(f)
@icon('armor_trapper_feet')
def _():
    def f():
        d='M-28 -46Q-6 -52 12 -46L14 -32C26 -34 46 -28 47 -10V0H-28Z'
        sh(d,CAN,s=8,h=2.6,inside=lambda:btoes(CAN[0])); sh('M-31 -54Q-8 -61 15 -54V-41Q-8 -47 -31 -41Z',HIDE,o=2.8,s=4,h=2)
        ln('M-27 -28L16 -20M-27 -16L18 -10',K,8); ln('M-27 -28L16 -20M-27 -16L18 -10',STR[1],3.6)
        sh('M-32 -3H52Q54 12 44 13H-26Q-34 10 -32 -3Z',('#8f8a78','#cfc8ae','#f6efd6'),s=5,h=2.2)
    boots(f,1.12,1)
if __name__=='__main__': save(['armor_trapper_'+k for k in('head','body','paws','feet')],'items4.json')
