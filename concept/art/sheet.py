"""python3 art/sheet.py <name> [cols] [cell px] -> writes art/<name>.html (a contact sheet) and checks the rules."""
import json,sys,re,os
import xml.etree.ElementTree as ET
os.chdir(os.path.dirname(os.path.abspath(__file__)))
n=sys.argv[1]; cols=int(sys.argv[2]) if len(sys.argv)>2 else 4; px=int(sys.argv[3]) if len(sys.argv)>3 else 240
d=json.load(open(n+'.json'))
for k,v in d.items():
    root=ET.fromstring(f'<svg>{v}</svg>')
    bad={e.tag for e in root.iter()}-{'svg','path','ellipse','circle','rect','polygon','line','g'}
    if bad or re.search(r'\b(id|class|style|filter|href)=|url\(',v): print('RULE BROKEN',k,bad)
c=''.join(f'<div><svg viewBox="0 0 160 160" width="{px}" height="{px}">{v}</svg><svg viewBox="0 0 160 160" width="40" height="40">{v}</svg><b>{k}</b></div>' for k,v in d.items())
open(n+'.html','w').write(f'<body style="margin:0;background:#4b5557;font:14px sans-serif;color:#fff;display:grid;grid-template-columns:repeat({cols},{px+50}px)">{c}')
rows=-(-len(d)//cols); print('sheet size',cols*(px+50),rows*(px+24),'bytes',len(json.dumps(d)))
