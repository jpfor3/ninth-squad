#!/bin/bash
# draws all detailed sprites into a folder (default game/art): ./bake/detail.sh [folder]
cd "$(dirname "$0")"; O=$(cd "${1:-../art}" && pwd); R=$(python3 detail.py "$O") || exit 1; echo "$R"
node ../../concept/shoot.mjs "file://$PWD/detail.html" "$O/pack_" ${R% *} ${R#* } 3 clear: wait:1500 shot:detail
