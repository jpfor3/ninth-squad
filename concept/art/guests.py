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
