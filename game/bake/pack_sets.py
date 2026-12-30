"""python3 bake/pack_sets.py -> pack_sets.html and ../art/pack_sets.json: icons of the Scavenger, Siege Gunner, Field Medic and Cinder Guard armour (concept/art/items5.py); prints the size of the picture.
SHEET=1 writes bake/new/sets_sheet.html instead: the new icons between old ones, large and at the size of the game."""
import json, os
H = os.path.dirname(os.path.abspath(__file__)); I = {k: v for n in ("", 2, 4, 5) for k, v in json.load(open(H + f"/../../concept/art/items{n}.json")).items()}; Z = 3; man = {}; body = ""
SLOTS = ("head", "body", "paws", "feet"); NEW = ("scavenger", "siege", "medic", "ember")
SVG = '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" style="display:block">%s</svg>'; PAGE = '<!DOCTYPE html><body style="margin:0;background:%s;overflow:hidden">%s'
if os.environ.get("SHEET"):
    for y, a in enumerate(("runner", "bulwark", "trapper") + NEW):
        for x, k in enumerate(SLOTS):
            body += f'<svg x="{x*150}" y="{y*150}" width="146" height="146" viewBox="0 0 160 160">{I[f"armor_{a}_{k}"]}</svg><svg x="{620+x*50}" y="{y*150+50}" width="44" height="44" viewBox="0 0 160 160">{I[f"armor_{a}_{k}"]}</svg>'
    open(H + "/new/sets_sheet.html", "w").write(PAGE % ("#565b57", SVG % (830, 1050, body))); print(830, 1050); raise SystemExit
for i, (a, k) in enumerate((a, k) for a in NEW for k in SLOTS): man[f"gear_{a}_{k}"] = [i * 66 * Z, 0, 64 * Z, 64 * Z, 0, 0]; body += f'<svg x="{i*66+1}" y="1" width="62" height="62" viewBox="0 0 160 160">{I[f"armor_{a}_{k}"]}</svg>'
open(H + "/pack_sets.html", "w").write(PAGE % ("transparent", SVG % (len(man) * 66, 64, body)))
json.dump(man, open(H + "/../art/pack_sets.json", "w")); print(len(man) * 66, 64)
