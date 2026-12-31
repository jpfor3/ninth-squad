"""how far every cat came, alone and by role: python3 bake/duel.py NAME (after bake/duel.sh NAME)"""
import sys,glob,re,random,statistics as S
H="rook boulder sonjimon ash sable flint vesper".split(); random.seed(1)
for o in sys.argv[1:]:
    L=[];e=0;to=0
    for f in glob.glob(f"bake/new/{o}/*.log"):
        t=open(f,errors="replace").read(); a,b,s=f.split("/")[-1][:-4].split("_")
        if "QUIRK" not in t: continue
        e+="SCRIPT ERROR" in t; to+="TIMEOUT" in t
        w=[int(x) for x in re.findall(r"^wave (\d+) ok",t,re.M)]; L.append((a,b,max(w) if w else 4))
    if not L: continue
    print(f"{o}: {len(L)} games, mean {S.mean(x[2] for x in L):.1f}, errors {e}, stalled {to}")
    for h in H:
        l=[w for a,b,w in L if a==h]; p=[w for a,b,w in L if b==h]; v=l+p
        q=sorted(S.mean(random.choices(v,k=len(v))) for _ in range(1000))
        print(f"  {h:9} both {S.mean(v):5.1f} [{q[25]:.1f} {q[975]:.1f}]  leads {S.mean(l):5.1f}  partner {S.mean(p):5.1f}  finished {sum(x>=25 for x in v)}/{len(v)}")
