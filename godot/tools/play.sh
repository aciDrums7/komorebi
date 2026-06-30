#!/usr/bin/env bash
# Launch Komorebi to play it (windowed, Forward+). Run from the repo root or anywhere.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec godot --path "$HERE" --resolution 1600x900
