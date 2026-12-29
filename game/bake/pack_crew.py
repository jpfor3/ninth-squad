"""python3 bake/pack_crew.py -> face and portrait of heroes added later, art/pack_crew.* (reuses the head of ui.html)."""
import json, os, subprocess
H = os.path.dirname(os.path.abspath(__file__)); A = json.load(open(H + "/../../concept/art/heroes.json")); L = ["sonjimon"]
B = json.load(open(H + "/../../concept/art/bosses.json")); I = json.load(open(H + "/../../concept/art/items2.json")); ICONS = ["gun_siren", "collar_clock", "collar_echo", "collar_oath", "gadget_lamp"]
u = open(H + "/ui.html").read(); head = u[:u.index("for(const r of[42,28,22,18])")]; tail = u[u.index("let x=0,y=0,row=0,man={}"):]
head = head.replace("document.body.insertAdjacentHTML", "Object.assign(ART," + json.dumps({**{k: A[k] for k in L}, "conductor": B["conductor"], **{k: I[k] for k in ICONS}}) + ");\ndocument.body.insertAdjacentHTML", 1)
open(H + "/pack_crew.html", "w").write(head + "for(const h of" + json.dumps(L) + "){add('face_'+h,52,62,K.face(h,26,34,20,'#aab5b6'));add('art_'+h,190,190,K.ic(h,95,95,188))}\nadd('talk_conductor',100,100,K.ic('conductor',50,50,98));add('boss_conductor',64,64,K.ic('conductor',32,32,62));for(const i of" + json.dumps(ICONS) + ")add(i,64,64,K.ic(i,32,32,62));\n" + tail)
r = subprocess.run(["node", "../../concept/shoot.mjs", "file://" + H + "/pack_crew.html", "../art/", "680", str(192 * len(L) + 70), "3", "clear:", "wait:900", "shot:pack_crew", "eval:man.js"], cwd=H, capture_output=True, text=True); print(r.stderr[:300])
m = json.loads(json.loads([l for l in r.stdout.splitlines() if l.startswith('"')][0])); json.dump(m["man"], open(H + "/../art/pack_crew.json", "w")); print(m["h"])
