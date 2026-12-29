"""python3 bake/pack_gear.py -> pack_gear.html and ../art/pack_gear.json: icons of the harpoon and the Riftwalker armour; prints the picture height."""
import json, os
H = os.path.dirname(os.path.abspath(__file__)); I = json.load(open(H + "/../../concept/art/items2.json")); Z = 3; man = {}; body = ""
L = [("gun_harpoon", "gun_harpoon")] + [(f"gear_rift_{k}", f"armor_riftwalker_{k}") for k in ("head", "body", "paws", "feet")]
for i, (n, src) in enumerate(L): man[n] = [i * 66 * Z, 0, 64 * Z, 64 * Z, 0, 0]; body += f'<svg x="{i*66+1}" y="1" width="62" height="62" viewBox="0 0 160 160">{I[src]}</svg>'
open(H + "/pack_gear.html", "w").write(f'<!DOCTYPE html><body style="margin:0;background:transparent;overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{len(L)*66}" height="64" style="display:block">{body}</svg>')
json.dump(man, open(H + "/../art/pack_gear.json", "w")); print(len(L) * 66, 64)
