"""python3 art/items2.py -> writes art/items2.json: the expansion icons, drawn with the helpers from items.py."""
from items import *
RIFT=('#17686a','#3fd0be','#d6fff6'); YEL=('#94701c','#e8bd3c','#fff0a0'); ROPE=('#7d6238','#c9a566','#f0dba8')

# ================= guns
@icon('gun_nailer')
def _():
    Y=tones('#dba02e')
    with at(78,80,-20,1.04):
        h='M-34 34C-46 52 -66 40 -64 20'; tube(h,5,'#55636a',2.8)
        sh('M-46 -4L-24 0L-26 38L-46 36Z',RUB,s=6); ln('M-41 10H-30M-41 18H-30M-41 26H-30','#55636a',2.4); guard('M-26 22Q-6 24 -4 8',2.4); ln('M-24 6L-18 14',K,3.4)
        for x in range(12,60,7): ln(f'M{x} 10l-7 26',K,5.4); ln(f'M{x} 10l-7 26','#c3cdcb',2.4)
        sh('M0 14L54 10L52 20L-2 25Z',GUN,o=2.8,s=3,h=1.6)
        sh('M58 -7.5H70L79 -4L70 -.5H58Z',('#849195','#dbe4e1','#ffffff'),o=2.8,s=2,h=0)
        sh('M40 -14H62V10L54 16H40Z',STEEL,s=5); ln('M47 -8V8M54 -8V8',STEEL[0],2.4)
        b='M-50 -24H-6L4 -30H34L44 -22V6L38 13H-10L-20 4H-50L-54 -4V-18Z'
        sh(b,Y,o=3.4,s=8,h=2.6,inside=lambda:[cut(b,PG(8,-40,18,-40,18,20,8,20),K),cut(b,PG(24,-40,30,-40,30,20,24,20),K)])
        sh('M-58 -22H-46V2H-58Z',GUN,s=4,h=1.6); sh(R(-40,-17,34,12,3),GUN,o=2.4,s=3,h=1.4); ln('M-34 -11H-24M-19 -11H-13','#c3cdcb',2.4); screw(36,-14,2.8); screw(36,4,2.8)
@icon('gun_harpoon')
def _():
    with at(79,82,-20,1.04):
        sh('M-34 -8L-64 -2Q-72 4 -70 14L-66 26L-52 20L-30 10Z',WOOD,s=6)
        sh('M-34 8H-16L-20 36Q-30 38 -40 34Z',RUB,s=5); guard('M-16 10Q-6 24 2 10',2)
        tube('M10 -7H62',4.5,'#c3cdcb',2.8)
        sh('M80 -7L56 -23L60 -11H50V-3H60L56 9Z',STEEL,o=3.2,s=4,h=2)
        ln('M20 14C34 30 52 24 50 -4',K,8); ln('M20 14C34 30 52 24 50 -4',ROPE[1],3.6); 
        sh('M-36 -16H34L40 -12V-1L34 6H-30L-36 0Z',GUN,s=6); sh('M26 -19H38V8H26Z',COPPER,s=4,h=1.6); sh('M-26 -25H4V-16H-26Z',STEEL,o=2.6,s=2,h=1.4)
        sh(E(4,15,24),GUN,o=3.4,s=6,h=2.6); sh(E(4,15,17),ROPE,o=2.6,s=5,h=0); ln('M-7 8Q4 1 15 8M-10 14Q4 7 18 14M-8 21Q4 14 16 21M-3 27Q4 22 11 27',ROPE[0],2)
        sh(E(4,15,6),STEEL,o=2.4,s=2,h=0); tube('M4 15L-12 34',3,'#849195',2); dot(-13,35,4.5,'#c8432a',2.4)
@icon('gun_siren')
def _():
    with at(75,82,-20,1):
        sh('M-34 -6L-64 -2V20L-56 22L-30 10Z',GUN,s=5); sh('M-70 -5H-60V23H-70Z',RUB,s=3,h=1.4)
        sh('M-30 8H-12L-16 38Q-26 41 -36 37Z',RUB,s=5); guard('M-12 10Q-2 26 6 10',2)
        sh('M4 8H20L18 30Q11 33 4 30Z',RUB,s=4)
        sh('M12 -13L30 -17L60 -38V34L30 13L12 9Z',RED,o=3.6,s=9,h=3); ln('M32 -14V10','#7a2217',3)
        sh(E(60,-2,13,37),CREAM,o=3.6,s=0,h=2.4); fl(E(61,-2,8.5,29),K); sh(E(62,-2,5,11),BRASS,o=0,s=3,h=0)
        b='M-38 -18H12L18 -13V8L12 13H-30L-38 6Z'
        sh(b,GUN,s=7,inside=lambda:cut(b,PG(-40,2,20,2,20,7,-40,7),'#e3a531')); sh(E(-10,-14,17),STEEL,o=3.2,s=5,h=2.2)
        for a in range(0,360,60): 
            with at(-10,-14,a): ln('M0 -12V-6','#222c31',4)
        dot(-10,-14,4.5,'#ff5a2a',2.2)
    for r in(0,): spark('M143 20Q151 29 152 42',ELC['light'],3); spark('M127 12Q133 15 137 19',ELC['light'],3)

# ================= Tagged: maroon leather, red wire, yellow ear tags, steel control collars
LE=tones('#7a4245',.45,.4); RO=tones(ACC.get('tagged','#b8505a'),.42,.4); WIRE='#e2505c'
def tag(x,y,r=0,k=1,num=True):
    with at(x,y,r,k):
        sh('M-5 -9H5L9 -3V13H-9V-3Z',YEL,o=2.6,s=3,h=1.4); dot(0,-3,2,K)
        if num: ln('M-4 4H4M-4 8.500H4',K,1.8)
def wire(d,w=3): ln(d,K,w+3.6); ln(d,WIRE,w)
@icon('armor_tagged_head')
def _():
    d='M26 64L24 14L58 32Q80 26 102 32L136 14L134 64Q142 94 124 118L104 134H56L36 118Q18 94 26 64Z'
    sh(d,LE,o=3.4,s=12,h=2.8,inside=lambda:[fl('M35 50L34 30L52 40ZM125 50L126 30L108 40Z','#3f2226'),cut(d,PG(70,20,90,20,90,70,70,70),RO[1]),stitch('M66 32V58M94 32V58','#d99a94',1.8)])
    o='M42 66Q80 50 118 66Q124 90 106 108Q80 118 54 108Q36 90 42 66Z'; fl(o,'#141b1f'); ln(o,K,7); ln(o,RO[2],2.4)
    sh('M40 70H92V92H48Q40 92 40 84Z',GUN,s=5); fl(R(48,76,38,9,2),K); fl(R(50,78,34,5,1),'#ff4a4a')
    sh(E(104,81,19),GUN,s=5,h=2.4); sh(E(104,81,11),('#8c1f2a','#ff4a4a','#ffd0c0'),o=2.6,s=4,h=0); fl(E(107,77,3),'#ffffff')
    sh('M34 112Q80 136 126 112L122 132Q80 154 38 132Z',STEEL,s=6,h=2.4); sh(R(68,122,24,20,3),GUN,s=3,h=1.6); dot(80,132,4.5,'#ff4a4a',2)
    wire('M124 74C146 84 140 108 118 118'); tag(130,34,-14,1.25); 
@icon('armor_tagged_body')
def _():
    both(lambda:[sh('M-30 26L-48 34L-64 92L-44 98L-32 66Z',LE,o=3.4,s=7,h=2.4),sh('M-67 86L-42 94L-46 108L-71 100Z',RO,s=4)])
    d='M46 26H114L120 80L130 144L84 138L80 122L76 138L30 144L40 80Z'
    sh(d,LE,o=3.4,s=11,h=2.6,inside=lambda:[cut(d,PG(30,128,80,124,80,134,28,140),RO[1]),cut(d,PG(80,124,130,128,132,140,80,134),RO[1]),ln('M80 44V126',K,3.4)])
    sh('M48 28L64 34L80 62L58 74L40 40ZM112 28L96 34L80 62L102 74L120 40Z',RO,s=5,h=2.2)
    sh('M50 26Q48 12 80 12Q112 12 110 26V34Q80 48 50 34Z',STEEL,s=5,h=2.4); fl(E(80,20,22,5),K); dot(80,35,4.5,'#ff4a4a',2.4); screw(60,32,2.6); screw(100,32,2.6)
    sh('M41 100H119L121 112H39Z',HIDE,s=4); sh(R(71,97,18,18,3),STEEL,o=2.6,s=3,h=0)
    wire('M46 72Q80 96 114 72'); tag(55,86,8); tag(80,91,0); tag(105,86,-8)
@icon('armor_tagged_paws')
def _():
    def f():
        sh(PAW,LE,s=8,h=2.6,inside=toes)
        sh('M-27 -8Q0 -22 27 -8L22 16H-22Z',RO,o=2.8,s=5,h=2); stitch('M-20 -6Q0 -16 20 -6','#f0b8b0',1.8)
        sh(CUFF,LE,s=6); wire('M-24 30L24 25M-25 39L25 34'); sh('M-28 43H28L29 56H-29Z',STEEL,o=2.8,s=4,h=1.8); dot(-14,49.5,3.4,'#ff4a4a',1.8); 
        tag(8,38,-8,1.1)
    gloves(f)
@icon('armor_tagged_feet')
def _():
    def f():
        d='M-28 -24Q-28 -30 -20 -30H-4L4 -42Q12 -46 24 -42Q48 -34 48 -10L46 0H-28Z'
        sh(d,LE,s=9,h=2.8,inside=lambda:[ln('M36 -4C35 -12 37 -18 41 -22M26 -4C24 -12 26 -20 31 -25',LE[0],2.6)]); fl('M-21 -28H-3L1 -34L6 -24Q-8 -18 -21 -24Z',K)
        sh('M2 -46L18 -48L27 -6H11Z',RO,s=4,h=2); dot(16,-28,3,'#c3cdcb',1.8)
        sh('M-32 -4H51V4L45 13H18L12 7H-6L-12 13H-30Z',WOOD,s=5,h=2.2); ln('M-22 3H8M26 4H42',WOOD[0],2)
        wire('M-20 -22C-34 -34 -42 -28 -37 -20',2.6); tag(-36,-13,10,.95,False)
    with at(0,-8): boots(f,1.12,5)

# ================= Riftwalker: near-black faceted plates, teal shards and seams
PLT=('#1b262c','#34444d','#6f8790'); CLO=('#1a2b30','#27474b','#4a8580')
def shard(x,y,r,l,w):
    with at(x,y,r):
        d=PG(-w*.7,0,-w,-l*.55,0,-l,w,-l*.6,w*.7,0); sh(d,RIFT,o=2.8,s=0,h=0,inside=lambda:[fl(PG(-w*.7,0,-w,-l*.55,0,-l,-w*.1,-l*.45,0,0),'#1f8f8a' if MAT[-1][0]>0 else '#8ff0e2'),fl(PG(0,-l,w,-l*.6,-w*.1,-l*.45),'#d6fff6')])
def seam(d,w=3): ln(d,K,w+3.4); ln(d,'#3fd0be',w); ln(d,'#d6fff6',w*.35)
@icon('armor_riftwalker_head')
def _():
    shard(80,36,0,30,8); shard(64,38,-16,22,6.5); shard(96,38,16,22,6.5)
    d='M24 62L20 14L54 34Q80 26 106 34L140 14L136 62L138 96L112 136L80 146L48 136L22 96Z'
    sh(d,PLT,o=3.6,s=12,h=3,inside=lambda:[cut(d,PG(80,20,140,20,140,60,80,56),'#425660'),fl('M32 48L30 30L48 40ZM128 48L130 30L112 40Z','#17686a')])
    sh('M30 68L76 78V104L44 100L30 84Z',('#17686a','#3fd0be','#d6fff6'),o=3.4,s=6,h=2.4); sh('M130 68L84 78V104L116 100L130 84Z',('#4a3a8c','#a98cff','#efe6ff'),o=3.4,s=6,h=2.4)
    ln('M44 78L56 92M110 80L104 94','#ffffff',3)
    seam('M80 48L77 62L83 74L78 92L82 108L79 120'); ln('M58 116L70 121M102 116L90 121M60 126L71 130M100 126L89 130',K,3); screw(36,104,2.8); screw(124,104,2.8)
@icon('armor_riftwalker_body')
def _():
    d='M44 40H116L122 90L138 130L118 126L110 146L94 132L80 150L66 132L50 146L42 126L22 130L38 90Z'
    sh(d,CLO,o=3.4,s=11,h=2.4,inside=lambda:ln('M56 100L50 134M104 100L110 134M80 108V140',CLO[0],3))
    for x,r,l,w in((30,-24,28,7),(42,-10,34,8)):
        shard(x,42,r,l,w); shard(160-x,42,-r,l,w)
    both(lambda:[sh('M-28 26L-58 32L-70 58L-60 74L-34 62Z',PLT,o=3.4,s=7,h=2.6),ln('M-58 42L-60 58',PLT[0],3)])
    sh('M50 26L64 32L80 50L96 32L110 26L116 62L98 94L80 104L62 94L44 62Z',PLT,o=3.4,s=9,h=2.8)
    sh('M56 26Q58 12 80 12Q102 12 104 26L80 48Z',PLT,s=5,h=2.4); fl('M66 26Q68 20 80 20Q92 20 94 26L80 38Z',K)
    seam('M50 62L66 68M110 62L94 68M80 92V103'); sh(PG(80,50,93,68,80,92,67,68),RIFT,o=3.2,s=0,h=0,inside=lambda:[fl(PG(80,51,68,68,80,91,78,70),'#1f8f8a'),fl(PG(80,51,92,68,78,70),'#d6fff6')])
@icon('armor_riftwalker_paws')
def _():
    def f():
        sh(PAW,CLO,s=8,h=2.4,inside=toes)
        for x,y,r in((-22,-22,-16),(-7,-30,-4),(10,-30,4),(25,-22,16)): shard(x,y,r,17,5)
        sh('M-34 -18L0 -26L34 -18L26 14L0 22L-26 14Z',PLT,o=3,s=6,h=2.4); seam('M4 -20L-5 -8L5 2L-3 15',2.8)
        sh('M-24 18L0 26L24 18L32 50L16 60L0 54L-16 60L-32 50Z',PLT,s=7,h=2.4); sh(PG(0,30,7,39,0,50,-7,39),RIFT,o=2.6,s=3,h=0)
    gloves(f)
@icon('armor_riftwalker_feet')
def _():
    def f():
        shard(-24,-30,-58,22,6); shard(-24,-44,-42,24,6.5)
        sh(boot(58,(-24,10)),CLO,s=8)
        sh('M-29 -64L-4 -56L16 -64L15 -44L-6 -36L-27 -44Z',PLT,s=5,h=2.2); sh('M-24 -34L-4 -28L12 -36L16 -20L-4 -12L-26 -16Z',PLT,s=5,h=2)
        sh('M20 -34L40 -28L51 -10V1H22L16 -14Z',PLT,s=5,h=2.4); seam('M32 -29L28 -18L34 -11L30 -3',2.4)
        sh('M-31 -3H53L46 10H26L20 5H-6L-12 10H-28Z',('#17686a','#3fd0be','#d6fff6'),s=4,h=2)
    boots(f,1.14,1)

# ================= collars
@icon('collar_clock')
def _():
    collar(HIDE,'#d99a2c'); sh(R(72,80,16,12,3),BRASS,s=3,h=0); ringlet(74,'#ffd876')
    sh(E(80,116,33),BRASS,o=3.6,s=8,h=3); sh(E(80,116,23),CREAM,o=3,s=5,h=0)
    ln('M80 97V101M80 131V135M61 116H65M95 116H99',K,3); ln('M80 116L73 104M80 116L92 111',K,3.6); dot(80,116,3,'#c8432a')
    ln('M97 99L87 106L93 119L84 126L89 137',K,2.4); ln('M99 101L90 107','#ffffff',1.8)
@icon('collar_echo')
def _():
    collar(tones('#4d5f78'))
    G=('#3a7f96','#8fdcee','#f0fdff')
    with at(98,106,-13,1.12): ln(TAG,K,6); ln(TAG,'#8fdcee',2.6); ln('M9 -4H10M8 6H10M7 16H9','#8fdcee',2.6)
    with at(82,109,-3,1.12): fl(TAG,'#3b5562'); ln(TAG,K,6); ln(TAG,'#5fb4c8',2.6,'5 4')
    with at(64,112,9,1.14): sh(TAG,G,o=3.4,s=7,h=2.8); dot(0,-20,4,K); fl('M-10 0C-10 -13 10 -13 10 0V18L5 13L0 18L-5 13L-10 18Z','#24505f'); dot(-4,1,2.6,'#f0fdff'); dot(4,1,2.6,'#f0fdff')
    ringlet(74)
@icon('collar_chain')
def _():
    def link(x,y,r,o=False):
        with at(x,y,r):
            d='M-14 -9H8M14 0Q14 9 6 9H-6Q-14 9 -14 0Q-14 -9 -6 -9' if o else R(-14,-9,28,18,9)
            ln(d,K,11.5); ln(d,'#849195',5.4); ln('M-6 -10.500H7' if not o else 'M-6 -10.500H4','#c3cdcb',2)
    for x,y,r in((50,26,-24),(80,19,0),(110,26,24)): link(x,y,r)
    for x,y,r in((27,43,-62),(133,43,62),(24,70,-105),(136,70,105),(36,95,-130),(124,95,130)): link(x,y,r)
    link(58,112,24); link(104,113,-32,True)
    with at(80,138,18): sh('M-13 -8L-2 -10L-5 0L-1 9L-13 8Q-17 0 -13 -8Z',STEEL,o=3,s=3,h=0)
    with at(99,140,-20): sh('M-5 -9L7 -8Q12 0 7 8L-4 9L0 0Z',STEEL,o=3,s=3,h=0)
    spark('M80 108L76 116M88 122L94 128',ELC['storm'],2.4)
@icon('collar_oath')
def _():
    I=('#3a4449','#66757b','#b4c2c2')
    sh('M10 66C10 26 46 14 80 14C114 14 150 26 150 66C142 46 112 38 80 38C48 38 18 46 10 66Z',('#1b2327','#2d383d','#5a686d'),o=3.6,s=0,h=2)
    d='M10 60C22 86 50 94 80 94C110 94 138 86 150 60V94C142 122 110 134 80 134C50 134 18 122 10 94Z'
    sh(d,I,o=3.8,s=11,h=3.6); ln('M16 80C34 102 56 107 80 107C104 107 126 102 144 80',I[0],2.6)
    ln('M34 101L42 111M46 105L50 114M112 116L122 108M128 96L132 104',I[0],2.4); ln('M26 104L36 113','#b4c2c2',2)
    for x,y in((22,90),(138,90)): sh(E(x,y,6.5),STEEL,o=2.8,s=3,h=0)
    sh(PG(80,98,92,113,80,128,68,113),('#1b2327','#2d383d','#849195'),o=3,s=0,h=2)

# ================= gadgets
@icon('gadget_bell')
def _():
    sh('M20 134H140V148H20Z',WOOD,s=5); sh('M28 136V28Q28 14 42 14H118Q132 14 132 28V136H118V32Q118 28 114 28H46Q42 28 42 32V136Z',STEEL,o=3.6,s=5,h=2.6)
    tube('M80 26V44',6,'#849195',3)
    d='M80 38C104 38 108 58 109 78C110 94 116 100 122 110H38C44 100 50 94 51 78C52 58 56 38 80 38Z'
    sh(E(80,114,12),GUN,o=3.4,s=4); sh(d,RED,o=3.8,s=12,h=3.6,inside=lambda:[cut(d,PG(30,86,130,86,130,94,30,94),'#dccfae')]); ln('M62 64L70 70L66 78','#7a2217',3)
    ln('M80 124C80 136 98 130 104 142',K,8); ln('M80 124C80 136 98 130 104 142',ROPE[1],3.6)
    screw(35,24,3); screw(125,24,3); spark('M20 58Q12 72 18 88',ELC['storm'],3.4); spark('M140 58Q148 72 142 88',ELC['storm'],3.4)
@icon('gadget_hook')
def _():
    c=E(58,108,34,26)
    for i,y in enumerate((8,0,-8)):
        with at(0,y): ln(c,K,15); ln(c,ROPE[1],8.6); ln(c,ROPE[0],8.6,'2 8')
    r='M84 84C104 82 88 60 98 52'; tube(r,8,ROPE[1],3.2); ln(r,ROPE[0],8,'2 8')
    with at(108,46,32):
        for m in(1,-1):
            with at(0,0,0,m,1): sh('M2 -22C10 -22 14 -14 24 -14C34 -14 36 -8 40 6L30 0C26 -4 20 -4 14 -6C8 -8 6 -12 2 -12Z',STEEL,o=3.2,s=3,h=2)
        sh('M-6 -38L0 -46L6 -38V18H-6Z',STEEL,s=4,h=2); sh('M0 -26L7 -14L4 6H-4L-7 -14Z',GUN,o=2.6,s=2,h=0); sh(R(-9,8,18,9,3),RED,o=2.8,s=3,h=0)
    sh(R(22,94,20,28,4),HIDE,s=5); ln('M27 101H37',HIDE[2],2)
@icon('gadget_lamp')
def _():
    ln('M46 62C30 4 130 4 114 62',K,10); ln('M46 62C30 4 130 4 114 62','#849195',4)
    sh('M62 36L70 22H90L98 36Z',GUN,s=4); sh('M48 50L58 34H102L112 50Z',tones('#4f7078'),s=5,h=2.6)
    g='M54 52H106Q118 82 106 112H54Q42 82 54 52Z'
    sh(g,('#d98a24','#ffd266','#fff6cf'),o=3.6,s=9,h=0); fl('M80 62C84 76 96 80 96 94C96 104 90 109 80 109C70 109 64 104 64 95C64 86 70 84 72 76C75 78 76 80 77 82C80 76 81 70 80 62Z','#ff8a2a'); fl('M80 86C82 92 88 94 88 101C88 106 85 108 80 108C75 108 72 106 72 101C72 95 78 94 80 86Z','#fffbe6'); ln('M102 60Q108 74 107 88','#ffffff',3.4)
    ln('M47 72H113M47 94H113',K,6.4); ln('M47 72H113M47 94H113','#849195',2.4); ln('M62 52Q54 82 62 112M98 52Q106 82 98 112',K,5.4); ln('M62 52Q54 82 62 112M98 52Q106 82 98 112','#849195',2)
    b='M46 110H114L122 136Q122 146 112 146H48Q38 146 38 136Z'
    sh(b,tones('#4f7078'),o=3.6,s=8,h=2.8,inside=lambda:cut(b,PG(30,126,130,126,130,132,30,132),'#d99a2c')); sh(E(122,122,8),BRASS,o=2.8,s=3,h=0)
    for d in('M30 60L20 55','M28 84H16','M130 60L140 55','M132 84H144'): spark(d,'#ffd266',3)

if __name__=='__main__':
    X=json.load(open(os.path.join(HERE,'..','data','expansion.json')))['new_content']
    save([f'gun_{g["id"]}' for g in X['guns']]+[f'armor_{s["id"]}_{t[0]}' for s in X['sets'] for t in DESIGN['slots']]+[f'collar_{c["id"]}' for c in X['collars']]+[f'gadget_{g["id"]}' for g in X['gadgets']],'items2.json')
