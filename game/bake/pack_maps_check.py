"""Reads content/maps.gd: overlap and flood-fill test on main.gd's 25-unit grid, plus a strict 110-unit lane test."""
import re,os,json
H=os.path.dirname(os.path.abspath(__file__)); s=open(H+'/../content/maps.gd').read()
f=s[s.index('FOOT'):s.index('static var')]; FOOT={a:(float(b),float(c)) for a,b,c in re.findall(r'"(\w+)": Vector2\((\d+), (\d+)\)',f)}
V=lambda t:[tuple(map(float,q)) for q in re.findall(r'Vector2\((-?\d+), (-?\d+)\)',t)]
man={**json.load(open(H+'/../art/sprites.json')),**json.load(open(H+'/../art/pack_maps.json'))}
def flood(rs,cell,grow,a):
    gw,gh=1600//cell,1000//cell
    b=lambda x,y:any(q[0]-grow<=(x+.5)*cell<q[0]+q[2]+grow and q[1]-grow<=(y+.5)*cell<q[1]+q[3]+grow for q in rs)
    k=lambda p:(min(gw-1,max(0,int(p[0]/cell))),min(gh-1,max(0,int(p[1]/cell))))
    bl={(x,y) for x in range(gw) for y in range(gh) if b(x,y)}; st=[k(a)]; seen=set(st)
    while st:
        x,y=st.pop()
        for n in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
            if 0<=n[0]<gw and 0<=n[1]<gh and n not in bl and n not in seen: seen.add(n); st.append(n)
    return lambda p:k(p) in seen and k(p) not in bl, gw*gh-len(bl)-len(seen)
for m in re.split(r'(?=\{"name")',s)[1:]:
    n=re.search(r'"name": "([^"]+)',m)[1]; bad=[]
    start,centre=V(m[m.index('"start"'):m.index('"gates"')]); g=V(m[m.index('"gates"'):m.index('"rects"')]); gates=[(g[i],g[i+1]) for i in range(0,8,2)]
    base=[tuple(map(float,q)) for q in re.findall(r'Rect2\((-?\d+), (-?\d+), (\d+), (\d+)\)',m)]
    pr=[(a,float(x),float(y)) for a,x,y in re.findall(r'\["(\w+)", (\d+), (\d+)\]',m)]; R=[(a,(x,y-FOOT[a][1],*FOOT[a])) for a,x,y in pr]
    hit=lambda a,b:a[0]<b[0]+b[2] and b[0]<a[0]+a[2] and a[1]<b[1]+b[3] and b[1]<a[1]+a[3]
    for i,(a,r) in enumerate(R):
        if a not in man: bad.append('no sprite '+a)
        bad+=[f'{a} in rect {q}' for q in base if hit(r,q)]+[f'{a} x {b}' for b,q in R[i+1:] if hit(r,q)]
    rs=base+[r for _,r in R]
    clear=lambda p,d:not any(q[0]-d<p[0]<q[0]+q[2]+d and q[1]-d<p[1]<q[1]+q[3]+d for q in rs)
    for nm,p in(('start',start),('centre',centre)):
        if not clear(p,40): bad.append(nm+' tight')
    for i,(c,sp) in enumerate(gates):
        for t in range(-10,11):
            p=(c[0]+sp[0]*t/10,c[1]+sp[1]*t/10)
            if not clear(p,25): bad.append(f'gate {i} spread'); break
    if n!='Crossroads' and any(hit(q,(1440,gates[1][0][1]-90,160,180)) for q in rs): bad.append('boss entry')
    for cell,grow in((25,9),(25,25),(10,55)):
        ok,iso=flood(rs,cell,grow,centre); lost=[k for k,p in[('start',start)]+[(f'g{i}',q[0]) for i,q in enumerate(gates)] if not ok(p)]
        if lost: bad.append(f'cell {cell} grow {grow}: cut off {lost}')
        if grow==9 and iso: bad.append(f'{iso} isolated free cells')
    print(n,bad or 'OK')
