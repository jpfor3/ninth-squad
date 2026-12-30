"""python3 art/items5.py -> writes art/items5.json: the Scavenger, Siege Gunner, Field Medic and Cinder Guard armour, drawn with the helpers from items.py."""
from items import *
ROPE=('#7d6238','#c9a566','#f0dba8')
def crack(d,w=3): ln(d,K,w+3.4); ln(d,'#ff8a2a',w); ln(d,'#ffe08a',w*.4)

# ================= Scavenger: patched canvas, bottle caps, pouches, rope
CV=tones('#b08a3e',.45,.42); PATCH=tones('#6f7d58'); RAG=tones('#a4553a')
def cap(x,y,r,c,k=1):
    with at(x,y,r,k): sh(gear(0,0,10,8.4,11),tones(c),o=2.4,s=3,h=0); fl(E(0,0,5.4),tones(c)[2]); dot(0,0,2.4,tones(c)[0])
def rope(d,w=6): ln(d,K,w+5); ln(d,ROPE[1],w); ln(d,ROPE[0],w,'2 6')
def pouch(x,y,w,h,p=HIDE):
    sh(R(x,y,w,h,4),p,o=2.8,s=5,h=1.6); sh(R(x-1.5,y-2,w+3,h*.46,3),(p[0],mix(p[1],p[2],.35),p[2]),o=2.6,s=3,h=1.4); dot(x+w/2,y+h*.4,2.4,BRASS[1],1.4)
def sewn(d,p,s): sh(d,p,o=1.8,s=3,h=0); stitch(s,'#f0dba8',1.9)
@icon('armor_scavenger_head')
def _():
    sh('M34 84L30 128Q44 146 58 134L62 92ZM126 84L130 128Q116 146 102 134L98 92Z',tones('#8a6a30'),o=3.4,s=8,h=2.2); rope('M46 118Q80 160 114 118',5); sh(R(73,131,14,15,4),HIDE,o=2.8,s=3,h=1.4)
    sh('M34 72L44 34Q50 16 68 22L80 27L94 19Q112 16 117 36L126 72Z',CV,o=3.4,s=11,h=2.8,inside=lambda:[ln('M80 28Q76 44 82 54',CV[0],3.4)]); sewn('M92 27L110 26L113 45L95 48Z',PATCH,'M95 31L107 30L109 42L97 44')
    b='M6 92Q8 78 34 68Q80 54 126 68Q152 78 154 92Q150 102 132 98Q80 82 28 98Q10 102 6 92Z'
    sh(b,CV,o=3.6,s=8,h=2.8); stitch('M18 90Q80 66 142 90','#f0dba8',2)
    sh('M32 58Q80 44 128 58L130 74Q80 60 30 74Z',HIDE,o=3,s=4,h=1.6)
    for x,y,r,c,k in((44,64,-14,'#c8432a',1),(67,59,8,'#3f8f96',1.05),(92,59,-5,'#dccfae',1.05),(116,64,16,'#d99a2c',1)): cap(x,y,r,c,k)
@icon('armor_scavenger_body')
def _():
    both(lambda:[sh('M-30 26L-50 34L-68 92L-46 101L-30 66Z',CV,o=3.4,s=7,h=2.4),sh('M-70 83L-45 93L-49 107L-74 97Z',HIDE,s=4)])
    d='M46 26H114L122 80L134 134L118 130L112 144L98 136L80 126L64 139L50 134L42 146L26 136L38 80Z'
    sh(d,CV,o=3.4,s=11,h=2.6,inside=lambda:ln('M80 44V126',K,3.4)); sewn('M94 52L113 50L115 68L96 70Z',PATCH,'M97 55L110 54L112 65L99 67'); sewn('M34 122L50 119L52 131L36 134Z',RAG,'M37 124L48 122')
    sh('M46 26Q80 6 114 26L106 46Q80 30 54 46Z',RAG,s=5,h=2.2); ln('M70 25L66 34M92 25L95 34',RAG[0],3)
    ln('M112 38L46 88',K,12); ln('M112 38L46 88',HIDE[1],7)
    for x,y,r,c in((96,50,10,'#c8432a'),(79,63,-8,'#3f8f96'),(62,76,12,'#dccfae')): cap(x,y,r,c,.86)
    rope('M36 92Q80 102 124 92',6.5); rope('M80 98Q74 112 78 124M80 98Q88 108 87 119',4)
    pouch(34,98,25,28); pouch(101,98,25,28); pouch(88,72,24,20,tones('#8a6a30')); sh(E(80,97,7),ROPE,o=3,s=3,h=0)
@icon('armor_scavenger_paws')
def _():
    def f():
        sh(PAW,HIDE,s=8,h=2.6,inside=toes); fl('M-28 -26C-33 -38 -21 -43 -15 -35L-14 -25ZM14 -24L18 -35C26 -43 35 -36 31 -25Z',tones('#d8a878')[1]); ln('M-29 -23L-14 -23M15 -23L31 -23',K,2.4)
        sh('M-27 -10Q0 -20 27 -10L23 13H-23Z',CV,o=2.8,s=5,h=2); sewn('M-13 -9L9 -11L10 6L-11 8Z',PATCH,'M-10 -6L6 -8L7 3L-8 5')
        sh(CUFF,CV,s=6); rope('M-23 27Q0 34 23 27',5); rope('M-24 38Q0 45 24 38',5); cap(0,34,10,'#c8432a',1)
    gloves(f)
@icon('armor_scavenger_feet')
def _():
    def f():
        sh(boot(54,(-26,13)),CV,s=9,h=2.6,inside=lambda:btoes(CV[0])); sh('M-31 -60L-20 -55L-9 -61L2 -55L17 -61L15 -42Q-8 -48 -29 -42Z',RAG,o=2.8,s=4,h=1.8)
        sewn('M22 -27L39 -22L43 -8L25 -10Z',PATCH,'M25 -23L36 -19L39 -11L28 -13'); rope('M-25 -32L13 -28',4.6); rope('M-24 -21L16 -20',4.6); cap(-5,-26,0,'#dccfae',.85)
        sh('M-32 -4H52V5Q50 13 42 13H18L12 8H-8L-14 13H-28Q-34 10 -32 -4Z',RUB,s=4,h=2)
    boots(f,1.12,1)

# ================= Siege Gunner: riveted steel, shells, the brace on the back
SI=tones('#7c6a58',.48,.42); SHELL=('#8a5719','#d99a2c','#ffd876')
def shell(x,y,r=0,k=1):
    with at(x,y,r,k): sh('M-5 -4Q-5 -15 0 -19Q5 -15 5 -4Z',COPPER,o=2.4,s=2,h=0); sh(R(-6,-5,12,20,1.5),SHELL,o=2.4,s=3,h=1.4); ln('M-5 11H5',SHELL[0],2)
def rnd(P,k=.7):
    for x,y,r in P: shell(x,y,r,k)
@icon('armor_siege_head')
def _():
    both(lambda:[sh('M-72 58H-52V112H-66Q-76 110 -76 98V68Q-76 60 -72 58Z',GUN,o=3.4,s=6,h=2),ln('M-68 70V100',GUN[2],3),shell(-60,38,-8,1.45)])
    d='M24 80Q22 24 80 22Q138 24 136 80L148 104L138 116L112 118V140L80 148L48 140V118L22 116L12 104Z'
    sh(d,SI,o=3.6,s=13,h=3.2); sh('M68 18H92L96 72H64Z',tones('#94806a'),o=3,s=5,h=2)
    sh('M22 66Q80 52 138 66L140 88Q80 74 20 88Z',GUN,o=3.4,s=5,h=2); fl('M34 92Q80 80 126 92L122 106Q80 95 38 106Z','#0d1418'); ln('M34 92Q80 80 126 92L122 106Q80 95 38 106Z',K,4); fl('M50 93L70 90V97L52 100ZM110 93L90 90V97L108 100Z','#ffb35a')
    rivets(STEEL[2],32,76,50,71,110,71,128,76,r=3.2); rivets(STEEL[2],80,28,80,44,80,60,r=2.8)
    for y in(116,125,134): ln(f'M66 {y}V{y+1}M80 {y+2}V{y+3}M94 {y}V{y+1}',K,5)
    ln('M42 38L50 52M118 40L110 46',SI[0],2.8)
@icon('armor_siege_body')
def _():
    sh('M36 4H48V40H36ZM112 4H124V40H112Z',STEEL,o=3.2,s=4,h=1.6); sh('M30 8H130V20H30Z',GUN,o=3.2,s=4,h=1.8); rivets(STEEL[2],42,14,118,14,r=3)
    sh('M44 30H116L122 70V138L110 146H50L38 138V70Z',RUB,o=3.4,s=8)
    d='M48 30L66 26L80 36L94 26L112 30L120 60L114 104H46L40 60Z'
    sh(d,SI,o=3.4,s=10,h=3,inside=lambda:ln('M80 38V104',SI[0],3.4)); rivets(STEEL[2],50,94,110,94,51,66,109,66,r=2.8)
    for m in(-1,1):
        with at(80,0,0,m): sh('M-24 26L-58 22Q-78 34 -74 66L-60 78L-36 66Z',SI,o=3.6,s=9,h=3); ln('M-64 38L-38 46',SI[0],3); rivets(STEEL[2],-62,60,-44,58,-54,32,r=3)
    for a in(1,0):
        with at(80,0,0,1 if a else -1):
            ln('M-34 34L36 104',K,17); ln('M-34 34L36 104',HIDE[1],11); rnd([(-27+i*11.4,41+i*11.4,45) for i in range(6)],.72)
    sh('M40 104H120V120H40Z',HIDE,s=4); sh(R(68,99,24,25,3),STEEL,o=3,s=5,h=1.8); dot(80,111,5,'#3e4b52',2.4)
    sh('M42 120H66L62 148H40ZM94 120H118L120 148H98Z',SI,o=3.2,s=6,h=2); rivets(STEEL[2],53,136,107,136,r=2.8)
@icon('armor_siege_paws')
def _():
    def f():
        sh(PAW,RUB,s=8,h=2.4,inside=lambda:toes('#55636a'))
        sh('M-37 -20Q-36 -34 -22 -36H22Q36 -34 37 -20L32 12H-32Z',SI,o=3.2,s=8,h=2.8); ln('M-30 -8H30',SI[0],3); rivets(STEEL[2],-24,-24,0,-26,24,-24,r=3); 
        for x in(-18,0,18): sh(R(x-7,-4,14,13,3),STEEL,o=2.4,s=3,h=1.4)
        sh('M-24 12H24L34 56H-34Z',GUN,s=7,h=2.4); tube('M-18 18V46',4.6,'#c3cdcb',2.4); tube('M18 18V46',4.6,'#c3cdcb',2.4); shell(0,36,0,1.05); sh('M-35 47H35L36 58H-36Z',SI,o=2.8,s=4,h=1.6)
    gloves(f)
@icon('armor_siege_feet')
def _():
    def f():
        ln('M-24 -50L-38 -4',K,11); ln('M-24 -50L-38 -4','#c3cdcb',5); sh('M-47 -6H-28V13H-47Z',STEEL,o=3,s=3,h=1.6)
        sh(boot(60,(-26,16)),SI,s=9,h=2.8); sh('M-31 -65H20V-50H-31Z',GUN,s=4,h=1.8); rivets(STEEL[2],-22,-57,-5,-57,12,-57,r=2.6)
        sh('M-22 -45H14L16 -20L-4 -12L-23 -20Z',STEEL,s=6,h=2.2); rivets(GUN[1],-14,-36,6,-36,r=2.4); sh('M20 -34C38 -35 52 -26 52 -8V2H16Z',SI,s=6,h=2.8); rivets(STEEL[2],28,-24,42,-15,r=2.6)
        sh('M-34 -4H56V13H-34Z',GUN,s=4,h=2); ln('M-18 4V12M0 4V12M18 4V12M36 4V12',K,3.4)
    boots(f,1.03,3)

# ================= Field Medic: off-white canvas, green cross, bandages
ME=('#918b78','#d9d4c4','#fffdf2'); GRN=('#1f5a38','#3f9a5a','#9ade9c'); GAU=('#a89f88','#efe8d4','#ffffff')
def cross(x,y,r,k=1):
    with at(x,y,r,k): sh('M-5 -14H5V-5H14V5H5V14H-5V5H-14V-5H-5Z',GRN,o=2.8,s=4,h=1.6)
def wrap(d,w=9): ln(d,K,w+4.4); ln(d,GAU[1],w); ln(d,GAU[0],1.8)
@icon('armor_medic_head')
def _():
    sh('M32 76L26 126Q34 142 52 134L58 88ZM128 76L134 126Q126 142 108 134L102 88Z',ME,o=3.4,s=8,h=2.2); stitch('M36 122L50 126M124 122L110 126',GRN[1],2.6)
    sh('M34 46L30 16L58 30ZM126 46L130 16L102 30Z',ME,o=3.4,s=6,h=2.4); fl('M38 38L37 26L49 32ZM122 38L123 26L111 32Z',GRN[1])
    sh('M20 50Q24 28 54 26Q80 20 106 26Q136 28 140 50L132 88H28Z',ME,o=3.6,s=11,h=3,inside=lambda:ln('M36 56L40 70M124 56L120 70',ME[0],3))
    sh('M26 74Q80 60 134 74L136 94Q80 80 24 94Z',GRN,o=3.2,s=5,h=2); sh('M24 92Q80 76 136 92Q132 114 112 112Q80 100 48 112Q28 114 24 92Z',tones('#b9b29c'),o=3.4,s=6,h=2.4)
    sh(E(80,52,23),('#a89f88','#fbf7e8','#ffffff'),o=3.2,s=4,h=0); cross(80,52,0,1.05); sh(R(104,68,22,19,4),GUN,o=2.8,s=3,h=1.4); sh(E(115,77,6.5),('#d98a24','#ffe08a','#fff8d8'),o=2.4,s=2,h=0)
@icon('armor_medic_body')
def _():
    both(lambda:[sh('M-30 26L-48 34L-66 94L-46 101L-32 66Z',ME,o=3.4,s=7,h=2.4),sh('M-68 84L-44 92L-48 106L-72 98Z',GRN,s=4)])
    d='M46 26H114L120 80L132 146L86 140L80 122L74 140L28 146L40 80Z'
    sh(d,ME,o=3.4,s=11,h=2.6,inside=lambda:[cut(d,PG(28,130,80,124,80,133,26,140),GRN[1]),cut(d,PG(80,124,132,130,134,140,80,133),GRN[1]),ln('M80 44V126',K,3.4)])
    sh('M50 26L66 20L80 42L94 20L110 26L102 60L80 50L58 60Z',GRN,s=5,h=2.2)
    ln('M112 36L48 104',K,11); ln('M112 36L48 104',HIDE[1],6); cross(101,75,0,.86)
    sh('M40 98H120L122 110H38Z',tones('#a28c66'),s=4,h=1.6); sh(E(104,106,10),GAU,o=3,s=4,h=0); ln('M104 101Q110 106 104 110Q99 107 102 104',GAU[0],2)
    sh(R(32,92,42,36,5),tones('#b9b29c'),o=3.4,s=7,h=2.2); sh('M30 92Q30 88 34 88H72Q76 88 76 92V104H30Z',tones('#cbc5b2'),o=2.8,s=3,h=1.6); cross(53,112,0,.72)
@icon('armor_medic_paws')
def _():
    def f():
        sh(PAW,tones('#c9b08a'),s=8,h=2.4,inside=toes)
        for d in('M-29 -14L29 -6','M-29 -3L28 -16','M-27 9L26 3'): wrap(d,9)
        sh(CUFF,GAU,s=6,h=2,inside=lambda:ln('M-20 30L-9 29M12 27L20 26M-21 43L-9 42M12 40L22 39',GAU[0],2.4)); cross(0,38,0,.8); sh('M22 14L40 8L37 18L42 26L24 24Z',GAU,o=2.6,s=3,h=1.4)
    gloves(f)
@icon('armor_medic_feet')
def _():
    def f():
        sh('M-24 -48L-42 -58L-39 -46L-48 -38L-24 -36Z',GAU,o=2.8,s=4,h=1.6); sh('M-24 -58H12L14 -32C26 -34 46 -28 47 -10V0H-26Q-28 -14 -22 -30Z',tones('#c9b08a'),s=8)
        for d in('M-22 -53L11 -57','M-22 -42L12 -46','M-21 -31L14 -35','M-23 -19L22 -29','M-24 -8L34 -25'): wrap(d,8.4)
        sh('M24 -31C38 -32 49 -24 49 -8V0H18Z',ME,s=5,h=2.2); cross(-5,-39,0,.72)
        sh('M-31 -4H52Q54 10 44 12H-25Q-33 9 -31 -4Z',GRN,s=4,h=2)
    boots(f,1.1,4)

# ================= Cinder Guard: a charred fire brigade coat, seams that still glow, ash
EM=tones('#d9622b',.5,.42); COAL=('#1d1716','#4b322d','#9a7264'); ASH=('#6b6660','#a8a197','#e4ddd0'); BAND=('#a08a2c','#e6d25a','#fff8c0')
def flame(x,y,k=1,r=0):
    with at(x,y,r,k): sh('M0 -20C3 -10 12 -6 11 5C10 14 -10 14 -11 4C-11 -3 -6 -5 -5 -11C-2 -9 -1 -7 -1 -4C2 -8 2 -14 0 -20Z',('#c8432a','#ff8a2a','#ffd266'),o=2.6,s=3,h=0); fl('M1 -2C3 3 6 4 5 7C3 11 -5 11 -5 6C-5 3 0 3 1 -2Z','#fff0b0')
@icon('armor_ember_head')
def _():
    sh('M34 88L28 130Q54 150 80 148Q106 150 132 130L126 88Z',COAL,o=3.4,s=9,h=2.2); crack('M46 112L54 122L50 136M112 108L106 122L112 134',2.6)
    sh('M26 82Q26 28 80 28Q134 28 134 82Z',EM,o=3.6,s=12,h=3.2,inside=lambda:[fl('M28 82Q28 54 42 44L46 56L40 64L52 74L48 82Z','#3a2622'),fl('M134 82L112 82L118 70L112 62L124 54Q134 64 134 82Z','#8a3a1e'),ln('M58 38Q46 56 46 76M102 38Q114 56 114 76',EM[0],3)])
    sh('M60 70L61 26L66 12L73 17L80 6L87 17L94 12L99 26L100 70Z',COAL,o=3.4,s=6,h=2.4); crack('M80 18V44M70 26V42M90 26V42',2.6)
    sh('M6 100Q14 82 36 76Q80 64 124 76Q146 82 154 100Q142 112 122 102Q80 88 38 102Q18 112 6 100Z',COAL,o=3.6,s=6,h=2.4); crack('M22 96Q80 72 138 96',2.8)
    sh('M56 44Q80 34 104 44L102 74Q96 88 80 94Q64 88 58 74Z',BRASS,o=3.4,s=6,h=2.4); flame(80,68,1.15)
@icon('armor_ember_body')
def _():
    both(lambda:[sh('M-30 26L-50 34L-68 94L-46 102L-32 66Z',COAL,o=3.4,s=7,h=2.4),fl('M-59.500 69L-39 77L-42 86L-62.500 78Z',BAND[1]),sh('M-70 84L-45 94L-49 107L-74 97Z',EM,s=4)])
    d='M46 26H114L120 80L134 140L122 134L116 146L104 134L96 144L86 136L80 122L74 138L62 132L54 146L44 134L34 144L26 138L40 80Z'
    sh(d,COAL,o=3.4,s=11,h=2.4,inside=lambda:[cut(d,PG(30,106,130,106,132,117,28,117),BAND[1]),cut(d,PG(30,110,130,110,130,113,30,113),'#fff8c0'),ln('M80 40V126',K,3.4)])
    crack('M46 126L52 118L48 104M112 128L106 118L112 100M100 66L106 78L98 88L104 98M58 70L52 80L60 92',2.8)
    sh('M44 26L64 20L80 34L96 20L116 26L121 56L98 60L80 50L62 60L39 56Z',EM,o=3.4,s=7,h=2.6,inside=lambda:fl('M44 54L50 44L58 50L64 57L60 58L42 55ZM116 54L112 42L104 50L100 58Z','#4b2a20'))
    sh('M54 24Q54 8 80 8Q106 8 106 24L96 40L80 30L64 40Z',COAL,o=3.2,s=5,h=2); crack('M62 22Q80 12 98 22',2.4)
    for y in(68,86): sh(R(68,y,24,9,3),STEEL,o=2.8,s=2,h=1.4); dot(80,y+4.5,2.4,K)
@icon('armor_ember_paws')
def _():
    def f():
        sh(PAW,COAL,s=8,h=2.4,inside=toes); fl('M-28 -24C-32 -38 -20 -42 -16 -34L-15 -26L-21 -29ZM-12 -36C-12 -50 -1 -50 0 -40L-1 -32L-6 -36ZM4 -36C6 -50 18 -48 17 -35L16 -28L10 -33ZM20 -32C28 -40 35 -32 30 -20L25 -26Z','#ff8a2a')
        crack('M-22 -10L-8 -14L0 -4L12 -12L22 -6M0 -4L-4 10L6 18',3.2)
        sh(CUFF,EM,s=6,inside=lambda:cut(CUFF,PG(-32,32,32,32,32,42,-32,42),BAND[1])); ln('M-24 32H24M-26 42H26',K,2)
    gloves(f)
@icon('armor_ember_feet')
def _():
    def f():
        sh(boot(60,(-27,15)),COAL,s=9,h=2.4,inside=lambda:btoes(COAL[0])); sh('M-31 -65L-18 -62L-6 -66L6 -62L19 -65L17 -47H-29Z',EM,s=4,h=2); sh('M-25 -40H14L15 -30H-24Z',BAND,o=2.6,s=3,h=0)
        crack('M-18 -24L-8 -18L-12 -8M20 -28L26 -18L36 -16L38 -6',2.8); sh('M-31 -2Q-20 -12 -8 -4Q4 -12 14 -3Q28 -12 52 -2V4H-31Z',ASH,o=2.6,s=3,h=1.4)
        sh('M-33 1H54L48 13H-28Z',('#a8361a','#ff8a2a','#ffe08a'),s=4,h=2)
    boots(f,1.12,1)
if __name__=='__main__': save([f'armor_{a}_{k}' for a in('scavenger','siege','medic','ember') for k in('head','body','paws','feet')],'items5.json')
