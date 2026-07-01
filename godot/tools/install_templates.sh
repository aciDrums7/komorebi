#!/usr/bin/env bash
# Install the Godot 4.7 export templates for headless CLI builds (tools/export.sh),
# without opening the editor. Downloads the official .tpz and extracts it into the
# per-user templates dir. Idempotent: skips the download if templates already present.
set -euo pipefail

VER="4.7.stable"
TPZ_URL="https://github.com/godotengine/godot/releases/download/4.7-stable/Godot_v4.7-stable_export_templates.tpz"

case "$(uname -s)" in
  Darwin) DEST="$HOME/Library/Application Support/Godot/export_templates/$VER" ;;
  Linux)  DEST="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$VER" ;;
  *) echo "unsupported OS"; exit 1 ;;
esac

if [ -f "$DEST/linux_release.x86_64" ]; then
  echo "templates already installed at $DEST"
  exit 0
fi

tmp="$(mktemp -d)"
echo "downloading templates (~1.3 GB)…"
curl -sL -o "$tmp/templates.tpz" "$TPZ_URL"
echo "extracting…"
unzip -q "$tmp/templates.tpz" -d "$tmp"
mkdir -p "$DEST"
# The archive contains a top-level 'templates/' dir; flatten it into DEST.
cp -f "$tmp/templates/"* "$DEST/"
rm -rf "$tmp"
echo "installed → $DEST"
