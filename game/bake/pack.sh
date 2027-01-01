#!/bin/bash
# after every change to a picture in art/: cuts them into the sheets the game loads (sheets/), see bake/pack.gd
cd "$(dirname "$0")/.."; cp bake/pack.gd t_pack.gd; timeout 90 ./gd.sh --headless -s t_pack.gd 2>&1 | grep "pieces\|ERROR"; rm -f t_pack.gd t_pack.gd.uid; ./gd.sh --headless --import > /dev/null 2>&1; ls -la sheets | awk '{s+=$5} END{print s/1e6 " MB on disk"}'
