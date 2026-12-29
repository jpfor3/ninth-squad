"""Bosses and rats of the endless mode that came later. Helpers come from chars.py, all look left, feet at y=150 (bosses) or 146 (rats).
game/bake/pack_guests.py renders them, in several poses, into game/art/pack_guests.png."""
import sys,os
sys.dont_write_bytecode=True
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import chars as C
from chars import *
from chars2 import lamp, glow
def sway(far,reach=9,lift=7): return C.sway(far,reach,lift) if hasattr(C,'sway') else (0,0)
def br(k=1.5): return C.breath(k) if hasattr(C,'breath') else 0
def fcut(d,c,op=1): p(d,c,op)

# ---------------------------------------------------------------- The Piper: a long patched coat, a wide hat, a flute made from a brass pipe
PIF=('#8a7d73','#51463f','#b8aa9c'); COAT='#59663a'; OCH='#c58a2e'; RUST='#a2492c'; BRASS='#e0ac3c'
def flute(l=66,hot=False):
    """mouth end at 0,0, points along -x"""
    if hot: s(f'M2 0H{-l}','#ffe07a',13,.22)
    b(f'M4 -3.6H{-l+4}L{-l-3} -6V6L{-l+4} 3.600H4Z',BRASS,2.2,2.4,dk='#9a6a18',lt='#fff0a8'); b('M-1 -5H5V5H-1Z','#7a4c2e',1.5,2)
    for x in range(-l+12,-10,8): e(x,-.4,1.5,f='#5b3a12')
    s(f'M{-l+7} -4V4M-13 -4V4',K,1.3)
def pihat(rot=0):
    with T(0,0,1,rot):
        b('M-36 -8Q-20 -20 4 -20Q30 -20 40 -8Q22 -9 6 -9Q-16 -8 -36 -8Z','#3d4a2a',3,lt='#7d8a52')
        b('M-17 -15Q-14 -34 4 -41Q20 -47 34 -39Q26 -34 27 -16Q6 -21 -17 -15Z','#4a5831',5,lt='#8f9c60'); s('M-16 -17Q6 -23 27 -17',RUST,4.4); s('M4 -38Q10 -32 8 -24',dark('#4a5831'),1.6)
        b('M22 -20Q30 -44 50 -50Q50 -32 30 -17Z','#c8432a',3,2.2,lt='#f08a6a'); s('M27 -20Q34 -36 47 -46',dark('#c8432a',.5),1.2)
def pihead(shut=False):
    with T(0,0): rhead(PIF,'#ffcf5a')
    if shut: p('M-24 -9L-4 -7L-3 2L-13 4L-20 -1Z',PIF[1]); s('M-21 -3Q-13 3 -5 0',K,2.4); s('M-20 -8Q-12 -11 -4 -7',PIF[2],2)
    p('M-46 9Q-40 24 -28 30Q-24 22 -14 20Q-24 13 -34 14Z','#d8cdbd'); s('M-41 14Q-36 22 -29 26M-33 14Q-30 20 -25 23',PIF[1],1)
def picoat(hem=0):
    h=hem
    b(f'M64 58Q80 50 100 57L108 80L106 104L{122+h} 136L112 132L106 142L97 132L88 140L80 130L70 141L62 133L50 138L62 102L60 80Z',COAT,7,lt='#8d9a5c')
    b('M67 60L84 55L85 96L72 99L64 82Z','#cfc2a4',4,2.2); s('M75 62V96',dark('#cfc2a4',.5),1.3); [e(74.5,y,1.5,f='#7a4c2e') for y in(70,79,88)]
    b('M84 54L97 56L95 76L88 98L83 98Z',lite(COAT,.1),3,2.2); b('M63 60L71 57L70 78L67 96L60 82Z',COAT,2,2.2)
    # patches sewn on
    b('M91 106L104 103L107 118L94 121Z',OCH,2.4,2); b('M62 108L74 110L71 124L58 121Z',RUST,2.4,2); b('M95 78L105 77L106 90L97 91Z','#7a6a8c',2,1.8)
    for d in('M90 109L87 110M91 115L88 116M97 104L97 101M102 104L102 100M106 109L110 108M107 115L111 114M97 120L98 124M103 119L104 122','M60 112L56 111M59 118L55 117M66 109L66 105M72 114L76 114M71 120L75 121','M96 82L93 82M97 87L94 88M105 82L109 81M106 87L109 87'): s(d,'#e8dcc0',1.1)
    b('M61 97L104 94L104 101L61 104Z','#4a3324',0,2.2); b('M72 95H81V106H72Z',BRASS,1.6,1.9)
def pilegs():
    q=sway(1,8,7); r=sway(0,8,7)
    limb([(94,104,13),(99+q[0]*.5,124+q[1]*.5,10),(96+q[0],138+q[1],8)],'#33302c',3); rfoot(98+q[0],SKIN,1,150+q[1])
    limb([(76,104,14),(68+r[0]*.5,124+r[1]*.5,11),(67+r[0],138+r[1],9)],'#403b34',3.5); rfoot(70+r[0],SKIN,1.05,150+r[1])
def pibag():
    s('M98 60L66 98','#5b3b26',5); b('M96 92Q112 88 120 96L118 118Q104 122 95 114Z','#7a5236',4,2.4,lt='#b08458'); p('M97 93Q110 90 119 97L118 104Q106 100 97 103Z','#94683f'); b('M103 82L118 84L117 95L102 94Z','#efe6cc',0,1.6); s('M105 86H115M105 89H113',K,1); e(108,103,1.8,f=BRASS)
def piper(pose='walk'):
    if pose=='lost': return piper_lost()
    tail([(98,112,9),(126,124,8),(134,146,7),(116,152,5),(108,148,3)],SKIN,(.4,.55,.7),dark(SKIN))
    if pose=='walk':
        limb([(98,64,15),(112,84,13),(106,100,10)],dark(COAT,.2),4,True)
    pilegs(); picoat(3 if pose=='play' else 0); pibag()
    y=br()
    if pose=='walk':
        with T(47,119,1.0,-50): flute(50)
        with T(80,42+y,.94,2): pihead(); pihat()
        limb([(72,64,16),(56,84,13),(52,102,10)],COAT,5,True,lt='#8d9a5c'); s('M50 95L58 98',OCH,4); fist(51,106,PIF,.85,60)
    else:
        limb([(96,62,15),(84,82,13),(44,72,10)],dark(COAT,.2),4,True); 
        with T(80,42+y,.94,3): pihead(True)
        with T(37,49+y,1.1,-14): flute(48,True)
        with T(80,42+y,.94,3): pihat()
        fist(28,54+y,PIF,.72,10)
        limb([(72,64,17),(56,86,14),(17,64,10)],COAT,5,True,lt='#8d9a5c'); s('M25 64L22 72',OCH,4); fist(11,59+y,PIF,.76,0)
def piper_lost():
    """on his knees, paws on his ears, the flute on the ground"""
    tail([(108,136,9),(134,140,8),(146,148,6),(132,152,5),(122,150,3)],SKIN,(.4,.55,.7),dark(SKIN))
    with T(42,146,1.04,8): flute(58)
    b('M70 82Q88 72 108 82L118 112L132 146L112 143L100 150L86 144L70 150L56 145L66 110Z',COAT,7,lt='#8d9a5c'); b('M74 84L90 79L90 116L78 118L70 104Z','#cfc2a4',4,2.2); s('M82 86V114',dark('#cfc2a4',.5),1.3)
    b('M96 116L110 113L114 129L100 132Z',OCH,2.4,2); b('M68 122L82 123L80 138L64 136Z',RUST,2.4,2); s('M95 119L92 120M97 126L94 127M103 113L103 110M112 119L116 118M66 126L62 125M65 132L61 131M74 122L74 118','#e8dcc0',1.1)
    b('M58 146Q58 136 72 136L90 140L88 150H58Z','#403b34',3,2.4); limb([(104,86,15),(120,72,13),(106,58,10)],dark(COAT,.2),4,True)
    with T(80,64+br(),.94,10): pihead(True)
    with T(80,62+br(),.94,14): pihat(6)
    limb([(76,88,16),(62,98,13),(70,72,10)],COAT,5,True,lt='#8d9a5c'); fist(73,66,PIF,.85,70); fist(104,56,PIF,.8,-60)

# ---------------------------------------------------------------- rats of the later waves, drawn with the pencils of mobs.py
import mobs as M
def drummer():
    """a big drum in front of the belly, both sticks up"""
    c,R,A=M.GREY,('#a83a30','#6d221d','#d8685a'),('#e2b04a','#9a6f22','#f7dc92')
    o=M.tail([(98,120),(128,138),(130,100),(154,112)],9,6)
    o+=M.limb('M70 118L58 130L56 136',12,(M.IRON[1],)*3)+M.boot(54,c=M.IRON)
    o+=M.limb('M72 82L44 66L36 40',10,(c[1],)*3)+M.ln('M38 44L14 20',M.K,7)+M.ln('M38 44L14 20','#e8d3a4',4)+M.ci(13,19,6.5,'#f3ead2',2.6)+M.hand(37,42,M.PINK,.95,70)
    o+=M.shp('M58 76L96 72L106 98L110 126L90 122L82 129L74 122L58 126L56 100Z',R,'M56 100L58 76L67 75L69 106L88 115L107 112L110 126L90 122L82 129L74 122L58 126Z','M88 73L96 72L106 98L106 106L94 92Z')
    for y in (82,91): o+=M.ln(f'M72 {y}L96 {y-3}',A[0],3)
    o+=M.limb('M94 118L102 128L98 136',13,M.IRON)+M.boot(98,c=M.IRON)
    # the drum, its skin to the left
    o+=M.strap('M60 74L98 104',M.LEATHER,6)
    o+=M.shp('M36 80L82 84L88 104L82 128L36 132Z',R,'M36 116L86 112L82 128L36 132Z','M36 80L82 84L84 90L36 88Z')
    o+=M.ln('M40 84L56 129L64 85L80 126',A[2],2.4)+M.ln('M81 84L87 104L81 128',M.K,8)+M.ln('M81 84L87 104L81 128',A[0],4.6)
    o+=M.el(36,106,13,28,A[0],3)+M.el(34,106,9.5,23,'#f3ead2',2)+M.el(33,106,4.5,11,'#d9c9a4')
    cap=M.shp('M-22 -10L-24 -34L22 -38L29 -5L10 -14Z',R,'M-22 -10L-24 -34L-10 -35L-10 -12Z','M10 -37L22 -38L29 -5L20 -10Z')+M.ln('M-23 -17L10 -23L28 -13',A[0],5)+M.shp('M-22 -10L2 -14L-10 -5L-31 -2Z',M.IRON,w=2.6)+M.ln('M-2 -38L-4 -56',M.K,9)+M.ln('M-2 -38L-4 -56','#f3ead2',5.5)
    o+=M.g(82,54,M.head(c,hat=cap,near=1),.82,6)
    o+=M.limb('M94 84L108 58L98 30',11,R)+M.ln('M98 34L82 6',M.K,7)+M.ln('M98 34L82 6','#e8d3a4',4)+M.ci(81,5,6.5,'#f3ead2',2.6)
    return o+M.hand(98,32,M.PINK,1,80)
UM=('#a83f3a','#6a2326','#e08a72')
def umbrella_body(open_):
    c,A=M.BROWN,('#caa24e','#8a6a28','#ecd08c')
    o=M.tail([(98,120),(126,138),(128,98),(154,108)],9,6)
    o+=M.limb('M72 118L60 129L57 136',12,(M.LEATHER[1],)*3)+M.boot(55)
    if not open_: o+=M.limb('M70 86L52 100L44 96',10,(c[1],)*3)+M.hand(43,95,M.PINK,.9)
    o+=M.shp('M60 76L96 72L104 98L112 130L94 124L84 131L74 124L58 129L56 100Z',A,'M56 100L60 76L68 75L70 106L88 115L108 114L112 130L94 124L84 131L74 124L58 129Z','M88 73L96 72L104 98L104 106L94 92Z')
    o+=M.ln('M78 78L82 122',A[1],2)+''.join(M.ci(76+i,86+i*8,2.2,M.IRON[0]) for i in range(4))
    o+=M.limb('M94 118L101 128L98 136',13,M.LEATHER)+M.boot(98)
    hat=M.shp('M-24 -9C-26 -30 -8 -38 8 -37C24 -35 32 -20 29 -3L10 -13Z',A,'M-24 -9C-26 -30 -8 -38 0 -37C-10 -30 -12 -20 -11 -11Z','M8 -37C24 -35 32 -20 29 -3C25 -18 18 -27 4 -32Z')+M.shp('M-22 -10L4 -15L30 -3L38 6L14 2L-8 -4L-32 -1Z',A,'M4 -9L36 5L14 2L-8 -4Z',w=2.6)
    return o+M.g(82,54,M.head(c,hat=hat,near=0,far=0),.82,4)
def umbrella():
    """open: the whole roof between him and you"""
    c=M.BROWN; o=umbrella_body(True)
    o+=M.ln('M96 90L20 84',M.K,7)+M.ln('M96 90L20 84','#94744f',3.6)
    roof='M40 14C6 28 -6 58 -4 86C-6 114 8 142 42 154C38 146 34 138 36 128C30 120 28 110 32 100C26 92 26 80 32 70C28 60 30 50 36 42C34 32 36 22 40 14Z'
    o+=M.shp(roof,UM,'M36 128C30 120 28 110 32 100C26 92 24 96 8 100C10 122 22 142 42 154C38 146 34 138 36 128Z','M40 14C6 28 -6 58 -4 86L4 78C6 54 18 30 38 22Z')
    o+=M.ln('M-4 86C8 78 20 72 32 70M-4 86C8 92 20 98 32 100M2 56C14 46 26 42 36 42M4 118C14 126 26 128 36 128',UM[1],2.6)+M.ln('M-4 86L-14 86',M.K,7)+M.ln('M-4 86L-13 86','#d5dcd8',3.4)
    o+=M.f('M12 46L18 40L20 60L10 66ZM8 72L18 70L18 78L6 80Z','#ffe9dc',.75)
    return o+M.limb('M92 80L84 98L66 90',11,('#caa24e','#8a6a28','#ecd08c'))+M.hand(62,88,M.PINK,1)
def umbrella_shut():
    """closed: he leans on it like on a stick"""
    o=umbrella_body(False)
    o+=M.ln('M38 60L38 146',M.K,7)+M.ln('M38 60L38 146','#d5dcd8',3.2)+M.shp('M38 74L47 84L45 122L38 136L31 122L29 84Z',UM,'M38 74L29 84L31 122L38 136L36 100Z','M42 80L47 84L45 118L42 110Z')+M.ln('M38 62C38 48 24 48 24 58',M.K,8)+M.ln('M38 62C38 48 24 48 24 58','#94744f',4.4)
    return o+M.limb('M92 80L74 88L46 72',11,('#caa24e','#8a6a28','#ecd08c'))+M.hand(40,68,M.PINK,1)
_glider=M.glider
def glider():
    """the first drawing with wings of old canvas: turquoise belongs to the squad"""
    o=_glider()
    for a,q in (('#2f9c94','#b08a55'),('#1e625f','#75582f'),('#62cdc0','#dcbf8c'),('#174b49','#59421f'),('#c98d4a','#97402f'),('#8c5c2d','#662a22'),('#e6b377','#c9705a')): o=o.replace(a,q)
    return o

# ---------------------------------------------------------------- The Harbour Master: a brass helmet, a canvas suit, boots of lead, air from a pump
DIV=('#8b8078','#524844','#b7a99c'); SUIT='#8c8a6a'; BR='#d39b3a'; LEAD='#5b666c'; RUB='#3c4346'
def helm(open_=False):
    """round 0,0 like rhead, look to the left"""
    be(4,-8,36,36,BR,8,lt='#ffe39a',hi=6)
    b('M-20 22Q4 34 32 20L38 32Q6 46 -26 33Z',BR,4,lt='#ffe39a'); [e(x,y,2,f='#7a5418') for x,y in((-17,29),(-6,33),(6,35),(18,33),(30,28))]
    s('M6 -43Q14 -22 10 24',dark(BR,.35),2)
    be(20,-8,10,11,'#7a5418',2,lw=2.4); e(20,-8,6.5,7.5,f='#25484f'); s('M20 -15V-1M14 -8H26',BR,2); p('M16 -12L20 -14L17 -7Z','#a9dbe0',.8)
    if open_:
        e(-15,-6,18,20,f=K); p('M-30 -10Q-22 -20 -10 -20Q2 -14 2 -2Q-2 10 -14 12Q-26 8 -30 -10Z','#1a2225')
    else:
        be(-15,-6,19,21,'#7a5418',3,lw=2.6); e(-15,-6,14.5,16.5,f='#1d3f47'); p('M-28 -8Q-20 -20 -8 -20Q-18 -12 -24 4Z','#7fc3cc',.75)
        e(-20,-7,3.4,f='#ffcf5a'); e(-9,-7,3.4,f='#ffcf5a'); s('M-31 -6H1M-15 -23V11',BR,2.4)
    b('M0 -44H14V-52H0Z',BR,2,2.2); b('M30 -26L42 -32L46 -24L34 -16Z',LEAD,2,2.2)
def divbody(low=False):
    b('M58 74Q66 58 92 58Q120 60 124 82Q128 106 118 124Q94 134 66 126Q50 108 58 74Z',SUIT,8,lt='#c4c19a'); s('M94 62Q100 92 94 126',dark(SUIT),1.8); s('M62 104Q92 114 122 102',dark(SUIT),1.6); s('M110 72L118 80M106 112L114 118',dark(SUIT),1.6)
    b('M100 92L114 90L115 104L101 106Z','#a2492c',2,2); s('M98 95L95 95M99 101L96 102M117 94L119 93M117 100L120 100','#e8dcc0',1.1)
    s('M64 116Q92 128 122 114','#4a3324',9); s('M64 116Q92 128 122 114','#6d4a30',5); [b(f'M{x} {y}H{x+13}V{y+13}H{x}Z',LEAD,2,2.2) for x,y in((68,116),(86,119),(104,114))]
    b('M66 66Q92 82 118 66L116 80Q92 94 66 80Z',BR,3,lt='#ffe39a'); b('M74 82L90 86L88 102L74 98Z',LEAD,3,2.4); s('M78 88L85 90M78 93L85 95','#9fb0b4',1.6)
def divlegs():
    q=sway(1,8,6); r=sway(0,8,6)
    for x,z,y,c in ((104,q,128,dark(SUIT,.2)),(76,r,128,SUIT)):
        limb([(x,112,24),(x+z[0]*.6,130+z[1]*.5,20),(x-1+z[0],140+z[1],18)],c,4); X=x+z[0]; Y=z[1]
        b(f'M{X+12:.1f} {134+Y:.1f}H{X-10:.1f}Q{X-25:.1f} {137+Y:.1f} {X-25:.1f} {151+Y:.1f}H{X+13:.1f}Z',LEAD,4,2.6); s(f'M{X-24:.1f} {147+Y:.1f}H{X+12:.1f}','#39444a',3.4); s(f'M{X-4:.1f} {135+Y:.1f}L{X-6:.1f} {145+Y:.1f}',BR,3)
def anchor():
    """ring at 0,0, hanging down"""
    with T():
        s('M0 4V50',K,11); s('M0 4V50',LEAD,6); s('M-12 14H12',K,9); s('M-12 14H12','#8b6a42',4.6)
        b('M-26 32L-30 46Q-18 62 0 62Q18 62 30 46L26 32L16 42L22 44Q14 52 4 52H-4Q-14 52 -22 44L-16 42Z',LEAD,3,2.6,lt='#aab7bb'); e(0,0,7,f='none' if False else K); e(0,0,3.4,f='#9fb0b4')
def dglove(x,y,r=1,rot=0):
    with T(x,y,r,rot): be(0,0,12,11,RUB,3,lw=2.6,lt='#76848a'); s('M-9 -3L-3 -1M-10 2L-4 3','#20282b',1.8); b('M8 -10L16 -9L16 10L8 10Z',BR,2,2.2)
def diver(pose='walk'):
    if pose=='open': return diver_open()
    tail([(110,116,9),(134,132,8),(144,148,6),(130,153,4)],SKIN,(.4,.55,.7),dark(SKIN)); y=br()
    if pose=='walk': limb([(110,74,20),(128,94,17),(122,112,14)],dark(SUIT,.2),4,True); dglove(121,117,1,80)
    else: limb([(110,74,20),(132,62,17),(140,44,14)],dark(SUIT,.2),4,True); dglove(141,38,1,100)
    divlegs(); divbody()
    with T(86,36+y,.92): helm()
    if pose=='walk':
        with T(40,98,1.0,8): anchor()
        limb([(72,76,22),(52,92,18),(42,96,14)],SUIT,5,True,lt='#c4c19a'); dglove(40,97,1.05,-20)
    else:
        limb([(72,76,22),(46,70,18),(24,64,14)],SUIT,5,True,lt='#c4c19a'); dglove(17,62,1.1,0)
def diver_open():
    """on one knee, the window of the helmet open, gasping for air"""
    tail([(112,138,9),(136,142,8),(148,150,6),(132,153,4)],SKIN,(.4,.55,.7),dark(SKIN))
    b('M104 128H128Q134 150 128 151H86Q88 134 104 128Z',LEAD,4,2.6); s('M88 147H129','#39444a',3.4)
    with T(0,24): divbody()
    limb([(74,132,24),(58,134,20),(56,144,17)],SUIT,4); b('M68 140H46Q32 142 32 152H69Z',LEAD,4,2.6); s('M33 149H68','#39444a',3.4)
    limb([(112,98,20),(130,116,17),(122,140,14)],dark(SUIT,.2),4,True); dglove(121,145,1,80)
    with T(82,64+br(),.92,8):
        helm(True)
        with T(-12,-2,.62): rhead(DIV,'#ffcf5a',opn=True,ear=False)
        p('M-34 8L-20 24L-6 22L-16 14Z',BR); s('M-31 -16Q-34 4 -20 18Q-6 22 2 10',BR,5); s('M-31 -16Q-34 4 -20 18Q-6 22 2 10','#ffe39a',1.4)
    limb([(70,102,22),(48,104,18),(38,90,14)],SUIT,5,True,lt='#c4c19a'); dglove(37,84,1.05,60)
    with T(24,74,1,-20): be(0,0,15,17,BR,3,lw=2.6,lt='#ffe39a'); e(0,0,10,11.5,f='#1d3f47'); p('M-6 -4L2 -9L-2 4Z','#7fc3cc',.8); s('M-13 0H13M0 -15V15',BR,2)
def pump(broken=False):
    """two-stroke air pump on a cart, 0..120 wide, feet at y=150"""
    b('M18 118H112V130H18Z','#6d4a30',3,2.6); s('M22 122H108','#94683f',2)
    for x in (34,96): be(x,138,13,13,'#4d3a2a',3,lw=2.8); e(x,138,8,f='#8d999c'); e(x,138,3,f=K); s(f'M{x-8} 138H{x+8}M{x} 130V146',K,1.6)
    if not broken:
        b('M30 72H56V118H30Z',BR,5,lt='#ffe39a'); b('M74 72H100V118H74Z',BR,5,lt='#ffe39a'); s('M30 84H56M30 106H56M74 84H100M74 106H100',dark(BR,.4),2)
        s('M43 72V50M87 72V60',K,9); s('M43 72V50M87 72V60','#c3cbc8',4.6); s('M24 44L106 62',K,12); s('M24 44L106 62',LEAD,7); be(65,54,7,7,BR,2,lw=2.4); s('M65 58V118',K,9); s('M65 58V118','#59666a',5)
        be(65,92,11,11,'#efe6cc',2,lw=2.6); s('M65 92L71 86','#c8432a',2.6); e(65,92,2,f=K); b('M100 96H114V108H100Z','#a2492c',2,2.4)
    else:
        b('M28 92L38 84L44 90L56 80V118H30Z',BR,5,lt='#ffe39a'); b('M74 96L84 88L90 98L100 90V118H74Z',BR,5,lt='#ffe39a'); s('M20 116L70 70',K,12); s('M20 116L70 70',LEAD,7); be(65,104,11,11,'#efe6cc',2,lw=2.6); s('M58 98L72 110M66 96L63 112',K,1.6)

# ---------------------------------------------------------------- The Lamplighters: brother and sister, long coats, a pole with a lamp
LMF=(('#7d7068','#453b37','#ab9c90'),('#96796a','#553d33','#c4a593'))
def pole(l=112):
    """grip at 0,0, the lamp hangs from a hook at the top"""
    s(f'M0 46V{-l+14}',K,8); s(f'M0 46V{-l+14}','#7a5436',4.4); s(f'M0 {-l+16}Q0 {-l-4} -16 {-l-4}Q-24 {-l-4} -24 {-l+4}',K,7.4); s(f'M0 {-l+16}Q0 {-l-4} -16 {-l-4}Q-24 {-l-4} -24 {-l+4}','#8d999c',3.8); s('M-4 -40H4M-4 -34H4',BRASS,3)
    with T(-24,-l+4,.95): 
        s('M-8 11Q-9 0 0 0Q9 0 8 11',K,4.4); s('M-8 11Q-9 0 0 0Q9 0 8 11','#8d999c',2); b('M-7 7H7L11 12H-11Z',LEAD,2,2.4); b('M-9 12H9Q12 21 9 31H-9Q-12 21 -9 12Z','#4a5a5c',3,2.4,lt='#a9c0c0'); s('M-4 12V31M4 12V31',K,1.4); b('M-11 31H11V36H-11Z',LEAD,2,2.4)
def lhat(i,c):
    if i==0: b('M-19 -13L-16 -46Q4 -53 25 -45L27 -12Q4 -20 -19 -13Z',c,5); s('M-18 -20Q4 -27 27 -18',OCH,4.4); b('M-33 -7Q-18 -18 4 -18Q24 -18 38 -8Q20 -12 4 -12Q-16 -12 -33 -7Z',c,3)
    else: b('M-21 -8Q-28 -38 2 -42Q34 -42 32 -6Q18 -20 4 -21Q-10 -20 -21 -8Z',c,6); b('M-24 -10Q-10 -24 6 -24Q24 -22 34 -6L30 1Q18 -14 4 -15Q-10 -15 -20 -4Z',OCH,3,2.2); be(20,-38,7,7,OCH,2,lw=2.2)
def lampfig(i,pose='walk'):
    F=LMF[i]; C=('#3f5670','#7c3f45')[i]; L=('#7f9ab4','#c07a78')[i]; y=br(1.2)
    if pose=='dark':
        tail([(104,140,8),(132,144,7),(142,150,5),(122,153,3)],SKIN,(.4,.55,.7),dark(SKIN))
        with T(38,146,.94,-82): pole(72)
        b('M64 92Q84 78 104 92L112 120L122 147L64 150L52 146L60 116Z',C,7,lt=L); limb([(80,136,17),(56,122,13),(50,146,10)],'#35373c',3.5); rfoot(50,SKIN,1,151); b('M74 92L92 88L90 112L76 114Z','#d8cdb4',3,2.2)
        limb([(100,98,15),(112,118,12),(92,130,10)],dark(C,.2),4,True); limb([(72,98,15),(50,112,12),(36,132,10)],C,4,True,lt=L); claw(33,136,F,.9,-30)
        with T(80,76+y,.9,8): rhead(F,'#ffcf5a'); lhat(i,C)
        return
    run=pose=='run'
    tail([(98,110,8),(124,116,7),(140,136,6),(126,148,3)],SKIN,(.4,.55,.7),dark(SKIN))
    q=sway(1,13,9); r=sway(0,13,9)
    if run: q,r=(26,-10),(-24,-4)
    limb([(94,100,13),(98+q[0]*.5,124+q[1]*.5,10),(95+q[0],140+q[1],8)],'#2c2e33',3); rfoot(97+q[0],SKIN,1,150+q[1]); limb([(78,100,14),(72+r[0]*.5,124+r[1]*.5,11),(70+r[0],140+r[1],9)],'#35373c',3.5); rfoot(72+r[0],SKIN,1.05,150+r[1])
    lean=-8 if run else 0
    limb([(98,62,14),(114,82,12),(104,98,9)],dark(C,.2),4,True)
    b(f'M{68+lean} 58Q84 50 {102+lean*.5} 58L106 84L104 102L122 {132-(-lean)}L106 128L98 134L90 112L80 134L68 128L56 134L66 100L62 80Z',C,7,lt=L); b(f'M{70+lean} 60L88 56L88 92L74 95L66 80Z','#d8cdb4',4,2.2); s('M77 62V93',dark('#d8cdb4',.5),1.3); b(f'M{86+lean*.5} 56L100 57L98 78L92 100L87 96Z',lite(C,.1),3,2.2); s('M64 98Q84 104 106 97',K,7); s('M64 98Q84 104 106 97','#6d4a30',4)
    b('M96 98L108 97L110 112L98 114Z',OCH,2,2); 
    with T(82+lean,42+y,.88,-2 if not run else -10): rhead(F,'#ffcf5a',opn=run); lhat(i,C)
    s(f'M{70+lean} 60Q84 68 100 58',K,10); s(f'M{70+lean} 60Q84 68 100 58',(OCH,'#4f7a5a')[i],6.4)
    if run:
        with T(44,84,.92,-62): pole()
        limb([(70,66,15),(54,82,12),(44,86,9)],C,5,True,lt=L); fist(42,86,F,.8,-20)
    else:
        with T(42,84,.98,-4): pole()
        limb([(74,66,15),(58,86,12),(45,84,9)],C,5,True,lt=L); fist(42,84,F,.8,0)
