# Art fragments

Each `art/<name>.json` is `{ "<id>": "<svg fragment>" }`. Every fragment is drawn for `viewBox="0 0 160 160"`.

Rules
- Only path, ellipse, circle, rect, polygon, line and g with transform. No ids, gradients, filters, text, images, style tags or classes, so fragments can be reused many times on one page.
- Flat colours in three tones per material: base, shadow (lower left), light. Light comes from the upper right.
- Bold, slightly angular silhouettes, readable at 40 px. Outline: #10171a, about 3 units, drawn on the big shapes.
- Mood: serious and gritty, not goofy. Animals stay cute through big heads and ears, never through smiles.
- World: a ruined modern city. Gear is scavenged military and workshop kit. Muted base colours, one strong accent each.
- Characters stand with feet at about y=146 and include no ground shadow.
- Cat and rat construction to match: see cat() and rat() in ../topdown.py, and ../ref/swarm.png for the look in game.
