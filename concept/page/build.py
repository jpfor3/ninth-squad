"""Merges the design data and all art into the concept page. Run: python3 page/build.py"""
import json,os,subprocess
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
g=json.load(open('data/design.json')); x=json.load(open('data/expansion.json')); n=x['new_content']
for k in('guns','mobs','sets','bosses'): g[k]+=n[k]
for q in n['guns']: g['fusions'][q['id']]=q['fusions']
for k in('collars','gadgets'): g[k]+=[[q['id'],q['name'],q['effect'].rstrip('.')] for q in n[k]]
g['mods']+=[[q['name'],q['effect'].rstrip('.')] for q in n['mods']]; g['evolved']+=n['evolved']
g['elites']+=[[q['name'],q['effect'].rstrip('.')] for q in n['elite_traits']]
g['spells']=n['spells']; g['instincts']=n['instincts']; g['regiments']=n['regiments']; g['crossed']=n['crossed_sets']
g['benefits']=n['extra_benefits']; g['newmaps']=n['maps']
for k in('story','endless','base','hero_growth','side_content','progression','release_plan','totals'): g[k]=x[k]
tr=json.load(open('data/traps.json')); g['traps']=tr; g['gadgets']=[q for q in g['gadgets'] if q[0]!='mine']; g['builds'].append(tr['build'])
g['instincts']['list']+=tr['instincts']; g['instincts']['families'].append(tr['family'])
new=lambda n,after,name,why: g['story']['chapters'][n-1]['unlocks'].insert(0 if not after else 3,dict(after_mission=after,kind='trap',name=name,why_now=why))
new(2,0,'Trap slot and Mousetrap mine','The station cellar is full of old mousetraps. Boulder adds the powder.'); new(7,3,'Sticky charge','Loose ground needs a charge that holds on.'); new(8,1,'Cage trap','The Tagged are more use alive.')
g['totals'].update(traps=len(tr['list']),charged_traps=len(tr['list'])*6,trap_combos=len(tr['combos']),gadgets=8,instincts=36,story_unlocks=56)
open('page/game-data.js','w').write('const GAME='+json.dumps(g,indent=1,ensure_ascii=False)+';\n')
art={}
for f in('mobs','heroes','bosses','items','mobs2','bosses2','items2','items3'):
    if os.path.exists(f'art/{f}.json'): art.update(json.load(open(f'art/{f}.json')))
open('page/art.js','w').write('const ART={\n'+',\n'.join(json.dumps(k)+':'+json.dumps(v) for k,v in art.items())+'\n};\n')
need=[m['id'] for k in('mobs','heroes','bosses') for m in g[k] if m['id'] not in('hollow','foreman_switchman')]+['gun_'+q['id'] for q in g['guns']]+['el_'+q['id'] for q in g['elements']]+[f"armor_{s['id']}_{p}" for s in g['sets'] for p in s['pieces']]+['mat_'+m['id'] for m in g['materials']]+['collar_'+c[0] for c in g['collars']]+['gadget_'+c[0] for c in g['gadgets']]+['trap_'+q['id'] for q in tr['list']]
print('missing art:',[q for q in need if q not in art] or 'none','| art',os.path.getsize('page/art.js')//1024,'KB, data',os.path.getsize('page/game-data.js')//1024,'KB')
t=g['totals']; real=dict(missions=sum(len(c['missions']) for c in g['story']['chapters']),guns=len(g['guns']),fusions=sum(len(v) for v in g['fusions'].values()),rat_types=len(g['mobs']),bosses=len(g['bosses']),mutators=len(g['endless']['mutators']),hero_skills=sum(len(b['skills']) for h in g['hero_growth'].values() for b in h['branches']),armour_sets=len(g['sets']),spells=len(g['spells']['list']),instincts=len(g['instincts']['list']),collars=len(g['collars']),gadgets=len(g['gadgets']),story_unlocks=sum(len(c['unlocks']) for c in g['story']['chapters'])-3,weapon_mods=len(g['mods']),evolved_weapons=len(g['evolved']))
print('count mismatches:',{k:(v,t[k]) for k,v in real.items() if t[k]!=v} or 'none')
for a,b in(('field','field'),('field-boss','field-boss'),('hero','swarm')):
    if os.path.exists(f'ref/{a}.png'): subprocess.run(['sips','-s','format','jpeg','-s','formatOptions','80',f'ref/{a}.png','--out',f'page/{b}.jpg'],stdout=subprocess.DEVNULL)
