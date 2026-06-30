#!/usr/bin/env bash
# Render the game windowed and capture the viewport to a PNG, then quit.
# Usage: tools/shoot.sh [out.png] [scene]
# (--headless can't be used: it disables rendering. This runs windowed and
#  relies on the scene's --screenshot handler to capture + quit.)
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"   # the godot/ project dir
OUT="${1:-/tmp/komorebi-shot.png}"
rm -f "$OUT"
godot --path "$HERE" --resolution 1280x720 -- --screenshot "$OUT"
[ -f "$OUT" ] && echo "shot: $OUT" || { echo "no png produced"; exit 1; }
