"""python3 art/chars2.py -> writes art/bosses2.json (story bosses and the Ivory portrait). Helpers come from chars.py."""
import sys,os,json
sys.dont_write_bytecode=True
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from chars import *
GOLDT='#c9a24a'; RED='#ff4a5e'; WARM='#ffb347'
MOR=('#8b8f92','#4d5358','#b6b9b8','#dcdad2','#e8c56a'); IVO=('#e6eaec','#97a4b2','#ffffff','#f7f8f6','#8fdcff')
def glow(x,y,r,c,k=.22): e(x,y,r,f=c,op=k); e(x,y,r*.66,f=c,op=k+.1)
def calm(F,tired=False,marks=lambda:None):
    """Same skull as face(), with a level gaze instead of the scowl."""
    f,dk,lt,mz,eye=F; b(SKULL,f,5,dk=dk,lt=lt); marks()
    p('M-19 -8L4 -6L6 1L-3 2L-17 -3ZM28 -8L17 -6L14 1L22 1L28 -3Z',mix(f,dk,.6))
    p('M-2 11Q3 4 13 3Q23 4 26.500 9Q25 19 12 21.500Q1 20 -2 11Z',mz); p('M-2 11Q-1 20 12 21.500Q17 21 20 19Q8 19 2 9Z',mix(mz,dk,.45))
    p('M9.500 3.500Q14 2.500 18.500 3.500L15 8Z','#4a2422'); s('M15 7V11.500M8 14.500Q11 13 15 11.500Q19 13 21.500 14' if not tired else 'M15 7V11.500M8 15.500Q10.500 12.500 15 11.500Q19 12.500 21 15',K,1.5)
    if tired:
        p('M-15 -.5L4 -2.500Q2 5 -5 5.500Q-12 5 -15 -.5ZM27 -.5L16.500 -2.500Q17 4.500 21 4.500Q25.500 4 27 -.5Z',eye); e(-4,1.2,1.6,2.8); e(21.4,.8,1.3,2.5); e(-3,0,.8,f='#fff')
        s('M-17 .5Q-8 -4 5 -3M28 .5Q22 -3.500 16 -3',K,2.6); s('M-13 7.500Q-6 10.500 0 7M-10 10.500Q-6 12 -2 10.500',dk,1.4)
        p('M-20 -6L-14 -12L-2 -12L6 -8L4 -5L-8 -7.500L-18 -2ZM29 -7L24 -12L17 -11L14 -7L16 -5L22 -7L28 -3Z',lt)
    else:
        p('M-16 -5L4 -1.500Q2 5.500 -5 6Q-13 4.500 -16 -5ZM27.500 -4.500L16.500 -1.500Q17 5 21 5Q26 4 27.500 -4.500Z',eye); p('M-16 -5L4 -1.500L3 1Q-8 -.5 -14.500 -1.500ZM27.500 -4.500L16.500 -1.500L17 1Q23 0 27 -1.500Z',dark(eye,.45)); e(-4.2,2,1.3,3.2); e(21.4,1.6,1,2.9); e(-2.8,.8,.8,f='#fff')
        s('M-20 -7.500L-15 -5L4.500 -1.800M29 -6L16 -1.800',K,2.4); s('M-15 -11L3 -8.500M27 -10.500L18 -8.500',dk,1.9)
    s('M-3 12L-18 10M-3 15L-17 18M26 10L37 8M25.500 13.500L37 16',lite(mz,.6) if tired else '#fff',.9)
def lamp(c,r=1):
    """Hangs from 0,0."""
    with T(s=r):
        glow(0,21,20,c,.16); s('M-8 11Q-9 0 0 0Q9 0 8 11',K,4.4); s('M-8 11Q-9 0 0 0Q9 0 8 11','#8d999c',2)
        b('M-6 7H6L9 12H-9Z',GUNM,2,2.4); b('M-8 12H8Q11 21 8 30H-8Q-11 21 -8 12Z',c,3,2.4,dk=mix(c,'#c2501c',.55),lt='#fff3c8'); p('M0 15Q6 22 3 27Q0 29 -3 27Q-6 23 0 15Z','#fffbe6'); s('M-4 12V30M4 12V30',K,1.4); b('M-10 30H10V35H-10Z',GUNM,2,2.4)
# ---------- The Switchman
def signal(x,y,c,r=6):
    glow(x,y,r*2.1,c,.2); be(x,y,r+2.4,None,GUNM,2,lw=2.4); e(x,y,r,f=c); e(x+r*.3,y-r*.3,r*.42,f='#fffbe6')
def lever():
    """Points up from 0,0 at the lower hand."""
    b('M-3.500 44L-3 -98H3L3.500 44Z','#7d898c',2.4,lt='#c5cfcd'); s('M6 -64V-94',K,4); s('M6 -64V-94','#aab5b6',1.8)
    b('M-14 36L14 36L18 48H-18Z',GUNM,4); b('M-9 28H9V37H-9Z','#a8402c',3,2.4); bolt((-8,42),(8,42))
    b('M-4.500 -100Q0 -108 4.500 -100V-80H-4.500Z','#a8402c',2.5,2.4); s('M-2 -96H2M-2 -91H2M-2 -86H2',K,1.2)
    glow(0,-54,17,'#ff9a3c'); b('M-9 -61L0 -66L9 -61V-47L0 -42L-9 -47Z','#59666a',2.5,2.4); be(0,-54,5.5,None,'#ff9a3c',2.5,lt='#ffe07a',lw=2); e(.6,-54.6,2.4,f='#fff7e0')
def switchman():
    F=('#746558','#3f3530','#a18f7f'); C='#33475a'; O='#d8642c'
    # signal post behind him
    b('M134 150L137 40H143L146 150Z','#59666a',3); b('M126 150L130 140H150L154 150Z',GUNM,3); s('M137 120L145 110M136 134L146 124M137 104L144 94',K,1.6)
    for a in(-32,32):
        with T(139,19,rot=a): b('M-19 -4H19V4H-19Z','#d9d5c6',2,2.4); p('M-17 -2.500H-10V2.500H-17ZM10 -2.500H17V2.500H10Z','#b5392a')
    b('M129 38Q140 31 151 38V74Q140 79 129 74Z','#2b363a',4); signal(140,47,'#ff4a2a',6); signal(140,65,'#7be36a',6)
    tail([(100,112,10),(122,120,9),(130,140,8),(114,151,6),(124,146,3)],SKIN,(.35,.5,.65),dark(SKIN))
    # stride
    limb([(94,104,15),(110,122,12),(112,140,9)],'#3a3a3e',3.5); rfoot(114,SKIN,1.05); limb([(82,106,16),(66,122,12),(64,140,9)],'#46454a',4); rfoot(66,SKIN,1.1)
    limb([(76,66,16),(54,82,13),(32,70,10)],dark(C,.2),4,True)
    b('M70 62Q86 50 104 60L112 84L108 104L126 134L114 131L112 141L100 130L92 110L84 134L74 128L64 136L72 104L68 82Z',C,7,lt='#6f8ba1')
    s('M88 60L84 106L79 128',dark(C,.55),2.2); s('M75 89Q90 93 106.500 88',O,7); s('M75 89Q90 93 106.500 88','#ffe9b0',2.2); s('M71.500 121L79 123M103 121L116 123.500',O,4.4)
    b('M70 101Q90 107 109 100L109 107Q90 114 69 108Z','#2b2320',0,2.2); b('M79 102H87V112H79Z',GOLDT,2,2); s('M100 60L74 100',"#2b2320",4.5)
    with T(103,104,.62): lamp('#7be36a')
    s('M92 74L94 82M96 72L98 80',dark(C),1.6)
    with T(23,102,.94,6): lever()
    fist(27,68,F,.88,-10)
    limb([(98,70,19),(84,104,15),(34,100,11)],C,5,True,True,lt='#6f8ba1'); s('M46.500 99L48.500 105',O,4.6); fist(22,98,F,.98,-8)
    s('M92 68L102 65M91 74L101 72',dark(C),1.6)
    b('M72 58L98 52L106 62L90 70L70 68Z',O,4)
    with T(93,45,s=.9,rot=-3):
        rhead(F,'#ffb52e'); b('M-20 -13Q-22 -30 -16 -34Q6 -46 30 -31L27 -12Q4 -20 -20 -13Z','#2c3b49',5,lt='#6f8ba1'); s('M-19 -17Q4 -25 27 -16',O,4); b('M-34 -6Q-22 -17 0 -18L0 -13Q-14 -12 -30 -3Z','#17191d',0,2.2); be(-5,-28,6,None,GUNM,1.5,lw=2.2); glow(-5,-28,9,'#ff4a2a',.2); e(-5,-28,4,f='#ff5a3a'); e(-4,-29,1.6,f='#ffe0c8'); p('M10 -14L26 -12L25 -9L12 -10Z','#17191d')
# ---------- Captain Morrow, drawn facing right and mirrored
def morrow_():
    F=MOR; C='#5f6a5c'; D='#2f3734'; TR='#8f3a30'
    tail([(56,110,10),(32,122,11),(10,140,10),(6,114,9),(18,98,4)],F[0],(.35,.52,.7),F[1])
    b('M60 98L44 108L22 140L34 136L36 146L48 137L60 142H98L106 145L112 134L124 138L106 98Z',dark(C,.5),4)
    leg([(93,104,18),(102,122,14),(104,134,12)],D,104,'#33302d'); leg([(72,104,19),(66,122,15),(64,134,13)],D,64,'#33302d')
    limb([(98,74,16),(116,80,14),(130,60,11)],C,4,True,lt='#93a08c'); b('M122 66L134 70L137 61L126 57Z',TR,2,2.4)
    with T(136,53,1.12): lamp(WARM)
    paw(134,53,F,1,-60)
    b('M58 70Q80 61 102 69L107 90L101 108L114 134L106 132L103 141L95 128L89 110L82 124L80 141L70 134L62 143L55 134L40 138L55 102L53 84Z',C,7,lt='#93a08c')
    p('M80 68L99 68L103 86L99 106L89 108L88 88Z','#394240'); s('M91 74L93 104','#5a6562',1.4)
    b('M74 66L84 64L93 86L87 104L78 88L82 80L74 78Z',TR,3,2.4); b('M97 66L103 69L107 88L102 100L100 84Z',TR,2,2.4)
    s('M62 106L52 134M74 108L69 130M106 114L110 126',dark(C),1.8); p('M96 116L103 118L99 125ZM60 118L67 116L64 126Z',D); s('M58 112L68 115M60 116L66 111','#b9b39c',1.2)
    b('M56 101L104 99L103 106L55 109Z','#2b2622',0,2.2); b('M85 98H94V109H85Z',GOLDT,2,2); pouch(68,102,11,13,'#5a4a38')
    for x,c in((66,'#8f9a96'),(71,'#8f3a30'),(76,GOLDT)): s(f'M{x} 84V90',c,3.4)
    with T(57,107,.86,31): shotgun()
    arm([(62,80,19),(44,98,17),(52,106,12)],C,F,TR,rot=28); s('M58 72L62 88',dark(C),1.6)
    b('M44 76Q50 63 68 66L71 77L58 88L43 86Z',C,4,lt='#93a08c')
    # Eighth Squad patch: two rings, one 8
    b('M47 74L61 69L63 82L55 87L46 83Z','#2b2622',0,2); e(55,75.5,2.6,f='#2b2622',st='#e6dcc0',w=1.7); e(55,81.2,2.9,f='#2b2622',st='#e6dcc0',w=1.7)
    b('M52 58L62 74L82 79L104 70L109 58L98 64Q78 72 52 58Z',C,3,lt='#93a08c'); s('M60 68Q80 78 104 65',TR,3)
    with T(80,43,rot=4):
        ears(F,'M-29 -5L-31 -37Q-24 -37 -19 -34L-20 -28L-14 -31L-3 -24Z')
        def m(): stripes(F[1]); p('M-28 -4Q-28 -14 -20 -20L-22 -8L-24 2ZM-28 10L-32 16L-19 19L-10 21L-16 13Z',F[2])
        calm(F,True,m); s('M23 -13L20 -5M21.500 5L20 9','#d9a49a',1.7)
        b('M4 20L9 32L13 25L18 31L21 19Q12 24 4 20Z',F[3],2,2.2); s('M10 24L11 28M15 23L16 27',F[1],1.1)
def morrow():
    with T(160,0,fx=-1): morrow_()
# ---------- Marshal Ivory
def ivory_head(cuff=True):
    ears(IVO,inner='#b98e92'); calm(IVO,marks=lambda:p('M-28 3L-19 5L-28 7ZM-27 11L-17 12L-25 15Z',IVO[1]))
    if cuff: s('M-30.500 -23L-25.500 -24.500M-30 -17.500L-25 -19',K,4.4); s('M-30.500 -23L-25.500 -24.500M-30 -17.500L-25 -19',GOLDT,2.3)
WH='#dfe3e2'; WD='#8794a3'; NAVY='#263241'
def ivory():
    def lg(P,f,far=False):
        c=mix(WH,WD,.6) if far else WH; (hx,hy),(kx,ky)=P
        limb([(hx,hy,11),(kx,ky,9)],NAVY,3); fx,fy=f
        limb([(kx,ky-4,15),((kx*.6+fx*.4),(ky*.6+fy*.4),14),(fx,fy-9,6)],c,5,dk=dark(c) if far else WD,lt='#ffffff')
        b(f'M{fx-12} {fy}L{fx-4} {fy-12}H{fx+4}L{fx+10} {fy}Z',NAVY,3); mx,my=kx*.45+fx*.55,ky*.45+fy*.55
        s(f'M{mx-4:.1f} {my-4:.1f}L{mx+4:.1f} {my-6:.1f}',GOLDT,2.6); be(kx,ky,8,None,c,3,dk=WD); e(kx,ky,4,f=GOLDT); e(kx,ky,1.8,f=NAVY)
    lg([(58,78),(26,82)],(18,140),True); lg([(112,78),(143,80)],(147,140),True)
    # cabin with the pilot standing in it
    b('M34 74L40 34Q50 13 74 12L98 20L102 74Z',NAVY,0); p('M38 72L43 36Q50 20 66 16L52 72Z','#3a4d62'); p('M84 16L96 21L98 50L90 70Z','#31425a')
    b('M46 78L51 58Q68 50 86 57L94 78Z',WH,4,dk=WD); b('M61 55L67 62L74 55L71 78H63Z',NAVY,0,2); b('M54 60L56 48L67 58L82 47L85 60L70 66Z',WH,2,2.2,dk=WD); s('M76 62V76',WD,1.4); s('M84 58L91 65',K,7); s('M84 58L91 65',GOLDT,4)
    with T(68,37,.58,fx=-1): ivory_head()
    s('M44 38Q46 26 56 19','#a9c6d8',2.2)
    # hull
    b('M98 20Q126 32 143 58Q147 70 135 82L108 98H64L40 90L31 74L34 68L100 71Z',WH,8,dk=WD,lt='#ffffff'); p('M100 71L140 62Q144 70 134 81L108 96L112 82Z','#b9c2c8'); s('M101 72L98 20M101 72L141 62M101 72L112 84L108 98',K,1.8)
    s('M40 74L99 77M106 66L137 58',GOLDT,2.6); s('M116 72L130 68M118 78L130 73',WD,2)
    # control mast: the weak point
    glow(122,14,14,RED); glow(122,32,15,RED,.12)
    b('M119.500 48L120.500 12H123.500L124.500 48Z',NAVY,2,2.4); q='M114 25H130M112 32.500H132M110 40H134'; s(q,K,6); s(q,RED,3.2); s(q,'#ffd9dc',1)
    b('M122 3L130 13L122 22L114 13Z',RED,4,dk='#a81f3c',lt='#ffc4c8'); p('M122 8L126 13L122 17L118 13Z','#fff0f0'); b('M109 46H134L139 56H106Z',GOLDT,3,2.4)
    b('M34 68L38 62L98 65L102 72L99 75L36 74Z',GOLDT,2.5,2.4)
    # seal on the hull
    b('M72 80H96L99 92L84 104L69 92Z',NAVY,3); b('M84 83L91 90L84 98L77 90Z',GOLDT,2,2); e(84,90.3,2.4,f=RED)
    # long guns
    b('M4 80H42V84H4ZM8 88H42V92H8Z',GUNM,0,2.4); s('M6 81.500H40M10 89.500H40','#aab5b6',1.2); b('M20 77L52 74L60 84L52 96L24 95Z',WH,4,dk=WD,lt='#ffffff'); s('M27 86L54 85',GOLDT,2.4); be(52,85,6,None,NAVY,2,lw=2.4); e(52,85,2.4,f=GOLDT)
    lg([(68,96),(44,104)],(52,150)); lg([(104,96),(126,102)],(116,150))
def ivory_bust():
    with T(160,0,fx=-1):
        C='#e9ebe8'; D='#93a0ae'
        # standing collar behind the head
        b('M34 122L38 84L62 100H104L128 82L132 118L84 140Z','#4a2230',4)
        b('M4 166Q4 132 32 122L62 108H104L130 118Q154 128 156 166Z',C,10,dk=D,lt='#ffffff')
        s('M34 138Q44 150 44 162M134 136Q128 148 129 162',D,2.4)
        b('M66 106H104L98 138L88 150L74 134Z',NAVY,4); b('M78 118L94 118L90 128L94 146L87 154L80 144L83 128Z','#8f2438',3,2.4)
        # double-breasted front with lapels
        b('M62 104L78 128L88 166H54L50 134L58 128L48 120Z',C,6,dk=D,lt='#ffffff'); b('M106 104L98 128L90 166H124L124 134L116 128L122 118Z',C,4,dk=D,lt='#ffffff')
        s('M63 109L76 131L85 164M105 109L98 130L92 162',GOLDT,2.4)
        for x,y in((66,142),(68,155),(106,142),(104,155)): be(x,y,3.4,None,GOLDT,1.5,lw=1.8,lt='#ffe9a8')
        # collar points
        b('M36 118L40 88L60 104L80 126L66 134Z',C,5,dk=D,lt='#ffffff'); b('M130 114L126 86L108 102L95 124L108 130Z',C,4,dk=D,lt='#ffffff'); s('M42 95L46 114L66 128M124 93L121 111L108 124',GOLDT,2.2)
        # epaulettes, cord and seal
        for q,f in(('M8 136Q12 118 36 118L46 128L38 138L12 146Z',range(12,40,5)),('M154 134Q150 118 132 114L124 122L130 134L150 142Z',range(131,153,5))):
            d=''.join(f'M{x} {141-(x-12)*.22 if x<80 else 134+(x-131)*.3:.1f}V{151-(x-12)*.22 if x<80 else 143+(x-131)*.3:.1f}' for x in f); s(d,K,5.6); s(d,GOLDT,3); b(q,GOLDT,5,lt='#ffe9a8')
        d='M42 130Q40 158 60 136M40 134Q48 170 64 140'; s(d,K,4.6); s(d,GOLDT,2.4)
        b('M112 136L122 136L117 144Z','#8f2438',0,2); glow(117,151,9,RED,.16); b('M117 142L125 151L117 160L109 151Z',GOLDT,2.5,2.2,lt='#ffe9a8'); b('M117 146.500L121 151L117 155.500L113 151Z',RED,0,1.4); e(118,150,1,f='#fff')
        with T(80,65,1.52): ivory_head()
if __name__=='__main__':
    d={f.__name__:frag(f) for f in(switchman,morrow,ivory,ivory_bust)}; json.dump(d,open('bosses2.json','w'),separators=(',',':')); print(os.path.getsize('bosses2.json'),{k:len(v) for k,v in d.items()})
