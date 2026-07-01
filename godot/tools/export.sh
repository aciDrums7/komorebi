#!/usr/bin/env bash
# Desktop export for Komorebi. Builds release binaries from export_presets.cfg into
# ../dist/<platform>/. Requires the Godot 4.7 export templates to be installed
# (Editor ▸ Manage Export Templates ▸ Download, or tools/install_templates.sh).
#
#   tools/export.sh            # export all three desktop presets
#   tools/export.sh Linux      # export a single preset by name
#
# macOS/Windows binaries are UNSIGNED — fine for itch.io downloads (the launcher
# handles Gatekeeper). Exit code = number of presets that failed.
set -uo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"

# preset name  ->  output path (relative to the godot/ project dir)
declare -a PRESETS=("Linux" "Windows Desktop" "macOS")
declare -a OUTS=("../dist/linux/komorebi.x86_64" "../dist/windows/komorebi.exe" "../dist/macos/komorebi.zip")

want="${1:-}"
fail=0
for i in "${!PRESETS[@]}"; do
  name="${PRESETS[$i]}"
  out="${OUTS[$i]}"
  [ -n "$want" ] && [ "$want" != "$name" ] && continue
  mkdir -p "$ROOT/dist/$(basename "$(dirname "$out")")"
  echo "── export: $name → $out ──"
  godot --headless --path "$HERE" --export-release "$name" "$out"
  code=$?
  if [ "$code" -ne 0 ]; then
    echo "  FAILED ($code)"
    fail=$((fail + 1))
  fi
done

echo "──────────────────────────────────────────────"
[ "$fail" -eq 0 ] && echo "EXPORT OK → $ROOT/dist/" || echo "EXPORT FAILED ($fail preset(s))"
exit "$fail"
