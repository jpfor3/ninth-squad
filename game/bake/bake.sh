#!/bin/bash
# renders all game art with headless Chrome into game/art
cd "$(dirname "$0")"; python3 bake.py; S=../../concept/shoot.mjs
HT=$(python3 -c "import json;print(json.load(open('size.json'))['h'])")
node $S "file://$PWD/sprites.html" ../art/ 680 $HT 3 clear: wait:700 shot:sprites &
node $S "file://$PWD/street.html" ../art/ 1600 1000 2 wait:2500 shot:street &
node $S "file://$PWD/ui.html" ../art/ 680 1160 3 clear: wait:900 shot:ui eval:man.js | tee ui.log &
wait
python3 -c "
import json
m=json.loads(json.loads([l for l in open('ui.log') if l.startswith('\"')][0])); json.dump(m['man'],open('../art/ui.json','w')); print('ui height',m['h'])"
ls -la ../art
