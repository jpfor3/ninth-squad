"""python3 art/items3.py -> writes art/items3.json: placed and thrown traps, drawn with the helpers from items.py."""
from items import *
CHE=('#b9791a','#f2b632','#ffe58c'); GLU=('#a8741c','#e2a63a','#ffe29a'); AMB='#ff4a2a'
def led(x,y,r=5,c=AMB): dot(x,y,r+2.4,'#222c31',2.2); dot(x,y,r,c); dot(x+r*.3,y-r*.35,r*.34,'#ffffff')
def wedge(k=1):
    b='M-26 6L22 -18Q32 -10 30 6V18H-26Z'
    sh(b,CHE,o=3,s=5,h=2); sh('M-26 6L22 -18Q32 -10 30 6Z',('#d99a2c','#ffd45a','#fff0b0'),o=2.6,s=2,h=1.6)
    for x,y,r in((-12,12,3.6),(4,11,2.6),(17,13,3.8),(12,-4,3)): dot(x,y,r,'#a86c14')
def coilrow(x0,x1,y,h,c=STEEL):
    k=int((x1-x0)/8)
    for i in range(k): tube(f'M{x0+i*8} {y+h}Q{x0+i*8-5} {y} {x0+i*8+4} {y-h}',3,c[2] if i%2 else c[1],2)
@icon('trap_snap')
def _():
    # charge under the board, tilted board, kill bar held open, bait plate in the middle
    sh('M20 112L78 140L142 104V118L80 154L20 126Z',GUN,o=3.4,s=6)
    for x,y in((34,124),(52,133)): sh(f'M{x} {y-6}l12 6v10l-12 -6Z',RED,o=2,s=2,h=1)
    ln('M92 144L132 121','#e3a531',4); led(108,137,4.4)
    b='M14 98L76 66L146 96L82 134Z'; sh('M14 98V110L82 146V134ZM82 134V146L146 108V96Z',(WOOD[0],WOOD[0],WOOD[1]),o=3.4,s=0,h=0)
    sh(b,WOOD,o=3.4,s=5,h=2.4,inside=lambda:[ln('M30 98L80 72M44 108L98 78M60 116L114 84M78 126L132 94',WOOD[0],1.8)])
    tube('M40 88L26 46Q24 36 34 32L78 14Q90 10 94 20L108 62',5,'#c3cdcb',3)
    for i in range(7): x,y=40+i*10.6,85-i*3.2; tube(f'M{x:.1f} {y+8:.1f}Q{x-6:.1f} {y-4:.1f} {x+5:.1f} {y-9:.1f}',3.4,'#c3cdcb' if i%2 else '#849195',2.2)
    sh('M66 104L92 91L112 100L86 115Z',BRASS,o=2.8,s=3,h=1.6)
    with at(90,92,-4,.84): wedge()
    tube('M58 118L44 104',3,'#c3cdcb',2); screw(28,99,3); screw(132,97,3)
@icon('trap_glue')
def _():
    sh('M10 104L74 72L150 102L84 142Z',(HIDE[0],HIDE[1],HIDE[2]),o=3.4,s=5)
    sh('M10 104V112L84 150V142ZM84 142V150L150 110V102Z',(HIDE[0],HIDE[0],HIDE[1]),o=3,s=0,h=0)
    sh('M28 104Q32 92 50 90Q60 78 78 82Q98 80 108 90Q132 92 132 103Q124 116 106 118Q98 132 80 130Q64 130 58 120Q32 118 28 104Z',GLU,o=3,s=6,h=2.6)
    for x,y,r in((56,104,5),(98,98,4),(82,116,6),(114,106,3)): dot(x,y,r,GLU[2])
    ln('M66 96Q70 104 64 110M92 106Q98 110 104 108','#a8741c',2.2)
    # tin pouring
    with at(98,46,34):
        sh('M-24 -26H24V26H-24Z',STEEL,s=7); sh('M-24 -14H24V14H-24Z',RED,o=2.6,s=6,h=1.6); sh(E(0,-26,24,8),GLU,s=3,h=1.6); fl('M-10 -7H10V7H-10Z',CREAM[1]); ln('M-5 0H5',K,2.4)
    drip(66,58,26,GLU[1],7)
@icon('trap_nails')
def _():
    sh('M22 128L118 60L144 74L48 146Z',RUB,o=3.4,s=6,h=2.2); ln('M42 126L126 67','#e3a531',3)
    for i in range(6):
        for dx,dy in((-6,-7),(13,2)):
            x,y=44+i*16+dx,122-i*11.6+dy; sh(f'M{x-5:.1f} {y+4:.1f}L{x:.1f} {y-22:.1f}L{x+5:.1f} {y+4:.1f}Z',STEEL,o=2.4,s=2,h=1.4)
    sh(E(114,58,28),RUB,o=3.6,s=8,h=2.6); sh(E(114,58,19),STEEL,o=2.8,s=5,h=2); sh(E(114,58,8),GUN,o=2.6,s=2,h=1.4)
    for a in range(0,360,45):
        with at(114,58,a): sh('M-4 -26L0 -39L4 -26Z',STEEL,o=2.2,s=1,h=0)
@icon('trap_cheese')
def _():
    for x in(44,68,92):
        sh(R(x,86,22,50,6),RED,o=3.2,s=6,h=2); fl(R(x+2,100,18,7),CREAM[1])
    sh('M34 112H124V124H34Z',GUN,o=3,s=4,h=1.6); led(79,118,4.6)
    with at(78,74,0,1.9): wedge()
    tube('M118 92C142 92 142 62 126 52',4,'#c9a566',2.6); sh(star(126,48,14,6,8,10),('#ff7a2a','#ffcf5a','#ffffff'),o=2.4,s=2,h=0)
@icon('trap_wire')
def _():
    ln('M36 78L126 96',K,7); ln('M36 78L126 96','#ff5a3a',3.4); ln('M36 78L126 96','#ffe0d0',1.2)
    for x,y in((34,64),(126,80)):
        sh(f'M{x-20} {y+62}L{x-4} {y+30}H{x+4}L{x+20} {y+62}L{x} {y+54}Z',GUN,s=4)
        sh(R(x-10,y-34,20,74,4),OLIVE,o=3.4,s=6,inside=lambda x=x,y=y:[cut(R(x-10,y-34,20,74),PG(x-14,y+a,x+14,y+a-9,x+14,y+a,x-14,y+a+9),'#e3a531') for a in(24,38)])
        sh(R(x-13,y-2,26,16,3),STEEL,o=2.8,s=4); led(x,y+6,4.2); sh(E(x,y-34,10,5),STEEL,o=2.6,s=2,h=1.4); tube(f'M{x} {y-38}v-10',2.6,'#849195',2)
@icon('trap_shock')
def _():
    C=ELC['storm']
    for x,y in((36,74),(124,84)):
        sh(f'M{x-24} {y+64}L{x-10} {y+44}H{x+10}L{x+24} {y+64}Z',GUN,s=4); sh(R(x-9,y-16,18,66,3),STEEL,s=6)
        for i in range(5): tube(f'M{x-12} {y+38-i*11}q12 7 24 0',4.4,'#c26a35',2.4)
        sh(E(x,y-26,16),('#8b7a1c',C,'#fff6c0'),o=3.4,s=6,h=2.4)
    spark('M54 44L74 56L70 34L92 54L90 40L108 56',C,3.4); spark('M50 92L66 102L74 86L88 106L108 96',C,2.8)
@icon('trap_plate')
def _():
    for a,b in((44,30),(116,130)): tube(f'M{a} 104L{b} 146',5,'#849195',3)
    b='M14 48Q80 18 146 48L140 108Q80 82 20 108Z'
    sh(b,OLIVE,o=3.6,s=10,h=2.8); sh('M28 56Q80 34 132 56L128 94Q80 72 32 94Z',GUN,o=2.8,s=5,h=1.6)
    for r,(y,k) in enumerate(((58,7),(75,7))):
        for i in range(k): t=(i-3)/3; dot(80+t*(42-r*2),y-4+abs(t)**2*10,4.2,'#c3cdcb',2)
    sh(R(70,14,20,18,3),STEEL,s=4); fl(R(74,19,12,7),'#ff5a3a'); sh('M58 106H102L98 124H62Z',RED,o=3,s=5); ln('M70 115H90',CREAM[1],3)
@icon('trap_yarn')
def _():
    tube('M118 118Q146 130 148 146',3.4,'#c3cdcb',2.4)
    c=E(76,82,56); sh(c,STEEL,o=3.8,s=12,h=3)
    for d in('M30 56Q76 30 122 58','M24 72Q76 44 128 74','M22 90Q72 62 130 92'): ln(d,'#4d5a5f',3)
    for d in('M54 34Q30 80 62 134','M72 28Q50 82 84 136','M92 30Q74 80 106 126'): ln(d,K,7); ln(d,'#c3cdcb',3)
    for x,y,r in((26,52,-50),(46,30,-25),(118,48,45),(132,84,90),(28,112,-125),(70,138,180),(112,126,140)):
        with at(x,y,r): sh('M-6 4L0 -16L6 4Z',RED,o=2.4,s=2,h=1.2)
    led(80,80,7)
@icon('trap_saw')
def _():
    ln('M8 128Q30 146 56 144M16 112Q30 128 46 130','#c5cbc2',4)
    with at(84,76,-12):
        p=[]
        for i in range(18):
            a=2*math.pi*i/18
            for da,r in((0,64),(.26,50)): p+=[r*math.cos(a+da),r*.9*math.sin(a+da)]
        sh(PG(*p),STEEL,o=3.6,s=9,h=2.4); sh(E(0,0,43,39),('#75381a','#b8492c','#ee8f62'),o=3,s=7,h=2.4); sh(E(0,0,29,26),CREAM,o=2.6,s=4,h=0)
        # sardine on the lid label
        sh('M-19 1Q-4 -13 12 0L22 -8V9L12 2Q-4 14 -19 1Z',TEAL,o=2.4,s=3,h=1.4); dot(-11,-1,2,K); screw(0,-32,3); screw(0,32,3)
@icon('trap_sticky')
def _():
    sh('M28 104Q18 124 38 130Q46 146 66 138Q86 152 102 138Q128 144 130 124Q142 108 126 98Z',GLU,o=3.4,s=7,h=2.6)
    for x in(34,64,94):
        sh(R(x,40,28,80,7),RED,o=3.4,s=8,h=2.4); sh(E(x+14,42,14,6),CREAM,o=2.6,s=2,h=1.2)
    sh('M28 66H128V94H28Z',GUN,o=3.4,s=5); fl(R(38,73,34,14,2),K); ln('M44 80H50M55 80H61','#7ff5e6',4); led(92,80,5); led(112,80,4,'#7ff5e6')
    tube('M78 36C78 14 104 12 112 26',4,'#3f8f8a',2.6); tube('M48 36C48 20 66 16 70 34',4,'#e3a531',2.6)
@icon('trap_cage')
def _():
    sh('M14 124L74 146L146 122V134L74 156L14 136Z',GUN,o=3.4,s=5); sh('M14 124L82 104L146 122L74 146Z',WOOD,o=3,s=4,h=1.8)
    for x,y in((34,118),(82,106),(128,118)): tube(f'M{x} {y}V40',4,'#849195',2.6)
    with at(78,122,0,.7): wedge()
    for x,y0,y1 in((16,48,126),(36,54,132),(55,61,139),(74,67,145),(98,61,138),(122,54,130),(144,48,122)): tube(f'M{x} {y0}V{y1}',5,'#c3cdcb',3)
    sh('M10 46L78 24L150 46L74 70Z',STEEL,o=3.6,s=5,h=2.4); sh('M10 46V56L74 80V70ZM74 70V80L150 56V46Z',(STEEL[0],STEEL[0],STEEL[1]),o=3.2,s=0,h=0)
    tube('M62 40Q64 10 80 10Q96 10 96 40',5,'#e3a531',3); led(74,75,4)
ICONS['trap_jump']=json.load(open(os.path.join(HERE,'items.json')))['gadget_mine']
save(['trap_'+t['id'] for t in json.load(open(os.path.join(HERE,'..','data','traps.json')))['list']],'items3.json')
