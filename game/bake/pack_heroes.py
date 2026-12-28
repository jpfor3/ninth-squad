"""python3 pack_heroes.py [render] -> four more heroes in the street and the escort cart (../art/pack_heroes.*), and pack_story.html with faces, portraits, armour icons and the Rat King."""
import sys,os,json,subprocess
HERE=os.path.dirname(os.path.abspath(__file__)); C=os.path.join(HERE,'..','..','concept'); sys.path.insert(0,C); sys.dont_write_bytecode=True
from topdown import *
import topdown as td
Z=3; S3=[]; GUN['none']=''
def add(n,w,h,ax,ay,c,f=''): S3.append((n,w,h,ax,ay,c,f))
FUR['sable']=('#5d463a','#35261f','#e3cdb0','#8fd6a0'); FUR['flint']=('#a8894f','#5e4824','#f1e2bd','#7fc4ff')
H={'ash':('white','set','#a56c3c','#6a4426',''),'vesper':('black','mask','#3c6a74','#2a4048',''),
'sable':('sable','mask','#d8d3c2','#8d897c',R(-3,-22,7,7,1,'#f4efe0')+R(-.6,-21,2.2,5,0,'#5fae6a')+R(-2,-19.6,5,2.2,0,'#5fae6a')),
'flint':('flint','gog','#c98f2c','#7a5518',S('M-6 -13L6 -13','#1b2326',2)+R(-7,-15,4,5,1,'#8d999c')+S('M9 -12L13 -6','#aab5b6',2.4))}
for n,(f,ge,co,dk,x) in H.items():
    for i,s in enumerate((-3,0,3)): add(f'{n}_{i}',52,60,26,55,cat(f,ge,co,dk,'none',0,s)+x,'cat')
wheel=lambda x: E(x,-6,8,8,'#1b2326',K,1.5)+E(x,-6,3.4,3.4,'#8d999c')
for i in range(3): add(f'cart_{i}',92,66,46,60,P('M-34 -12H34L38 -34H-38Z','#7a5a38')+S('M-36 -23H36','#4a3521',2)+R(-26,-52,22,20,2,'#93714c')+R(-2,-48,28,16,2,'#5b7072')+S('M-26 -42H-4M-15 -52V-32','#5b4128',2)+R(6,-45,10,10,1,'#e6dcc6')+R(9.6,-43.500,2.8,7,0,'#c8432a')+S('M36 -30L44 -40','#6d7775',3)+wheel(-22)+wheel(20)+G(0,0,1,''),'cat')
add('supply',60,62,30,54,P('M22 0h12l6 -10v-10h-18Z',K,x='opacity=".3"')+R(-22,-24,44,24,2,'#4f6b5f')+R(-22,-42,44,18,2,'#7d9c8b')+R(-6,-42,12,42,0,'#efe6d2')+R(-22,-26,44,4,0,'#2f4239')+R(-3,-16,6,10,0,'#c8432a')+R(-5.5,-13.500,11,5,0,'#c8432a')+R(-19,-20,7,4,1,'#1b2326')+R(12,-20,7,4,1,'#1b2326'),'cat')
man={}; x=y=row=0; body=''; W0=680
for n,w,h,ax,ay,c,f in S3:
    if x+w+2>W0: x=0; y+=row+2; row=0
    man[n]=[x*Z,y*Z,w*Z,h*Z,ax,ay]; body+=f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}"><g filter="url(#{f})">{c}</g></svg>'; x+=w+2; row=max(row,h)
HT=y+row+2
open(HERE+'/pack_heroes.html','w').write(f'<!DOCTYPE html><body style="margin:0;overflow:hidden;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="{W0}" height="{HT}" viewBox="0 0 {W0} {HT}" style="display:block"><defs>{td.D}</defs>{body}</svg>')
json.dump(man,open(HERE+'/../art/pack_heroes.json','w'))
# the interface half reuses the head of ui.html
u=open(HERE+'/ui.html').read(); head=u[:u.index("for(const r of[42,28,22,18])")]; tail=u[u.index("let x=0,y=0,row=0,man={}"):]
mid="""for(const h of['ash','vesper','sable','flint']){add('face_'+h,52,62,K.face(h,26,34,20,'#aab5b6'));add('art_'+h,190,190,K.ic(h,95,95,188))}
for(const h of['ivory_bust','morrow','thief'])add('talk_'+h,100,100,K.ic(h,50,50,98));
for(const i of[0,1,2])add('king_'+i,150,150,K.ic('king',75,75-(i==1?2:0),146));
for(const i of['collar_bell', 'collar_blood', 'collar_magnet', 'collar_twin', 'collar_gold', 'gadget_decoy', 'gadget_turret', 'gadget_mine', 'trap_plate', 'trap_wire', 'trap_jump', 'trap_yarn', 'mat_gland', 'mat_sinew', 'mat_vial', 'mat_coil', 'mat_rotor', 'mat_rift', 'mat_part'])add('k_'+i,64,64,K.ic(i,32,32,62));
for(const s of['runner','bulwark','storm','plague','night'])for(const p of['head','body','paws','feet'])add('gear_'+s+'_'+p,64,64,K.ic('armor_'+s+'_'+p,32,32,62));
"""
open(HERE+'/pack_story.html','w').write(head+mid+tail)
if 'render' in sys.argv:
    sh='../../concept/shoot.mjs'; url='file://'+HERE
    a=subprocess.Popen(['node',sh,url+'/pack_heroes.html','../art/','680',str(HT),'3','clear:','wait:700','shot:pack_heroes'],cwd=HERE)
    r=subprocess.run(['node',sh,url+'/pack_story.html','../art/','680','1100','3','clear:','wait:900','shot:pack_story','eval:man.js'],cwd=HERE,capture_output=True,text=True); a.wait(); print(r.stdout[:300],r.stderr[:500])
    m=json.loads(json.loads([l for l in r.stdout.splitlines() if l.startswith('"')][0])); mm=m['man']
    for i in range(3): mm[f'king_{i}'][4:]=[75,140]
    json.dump(mm,open(HERE+'/../art/pack_story.json','w')); print('height',m['h'])
