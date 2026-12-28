#!/bin/bash
# Godot, with all of its data kept inside cats-vs-rats/tools
D="$(cd "$(dirname "$0")" && pwd)"; export HOME="$D/../tools/home" XDG_DATA_HOME="$D/../tools/home/data" XDG_CONFIG_HOME="$D/../tools/home/config" XDG_CACHE_HOME="$D/../tools/home/cache" LANG=en_US.UTF-8
exec "$D/../tools/Godot.app/Contents/MacOS/Godot" --path "$D" "$@"
