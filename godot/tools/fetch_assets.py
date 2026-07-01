#!/usr/bin/env python3
"""Fetch CC0 assets for Komorebi and record provenance.

Downloads Poly Haven CC0 textures (1K JPG: albedo/normal/rough) used by the triplanar
terrain material into godot/assets/terrain/<name>/. Poly Haven blocks the default UA, so
we set one. Re-runnable: skips files already present. Everything Poly Haven serves is CC0.

Usage:  python3 tools/fetch_assets.py
"""
import json
import os
import sys
import urllib.request

UA = {"User-Agent": "Komorebi-game-assetfetch/1.0 (CC0 texture pipeline)"}
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TERRAIN_DIR = os.path.join(ROOT, "assets", "terrain")

# name -> Poly Haven slug. All CC0.
TEXTURES = {
    "grass": "leafy_grass",
    "rock": "aerial_rocks_02",
    "sand": "coast_sand_01",
    "snow": "snow_02",
}
# Poly Haven map key -> local filename stem. nor_gl = OpenGL-convention normal (Godot).
MAPS = {"Diffuse": "albedo", "nor_gl": "normal", "Rough": "rough"}
RES = "1k"


def api(url):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


def download(url, dest):
    if os.path.exists(dest):
        print("  skip", os.path.basename(dest))
        return
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=60) as r:
        data = r.read()
    with open(dest, "wb") as f:
        f.write(data)
    print("  ok  ", os.path.basename(dest), f"({len(data)//1024} KB)")


def main():
    os.makedirs(TERRAIN_DIR, exist_ok=True)
    manifest = []
    for name, slug in TEXTURES.items():
        print(f"[{name}] {slug}")
        out = os.path.join(TERRAIN_DIR, name)
        os.makedirs(out, exist_ok=True)
        files = api(f"https://api.polyhaven.com/files/{slug}")
        for phkey, stem in MAPS.items():
            if phkey not in files:
                print(f"  MISSING map {phkey} for {slug}", file=sys.stderr)
                continue
            entry = files[phkey][RES]["jpg"]
            download(entry["url"], os.path.join(out, f"{stem}.jpg"))
        manifest.append((name, slug))
    print("\nFetched:", ", ".join(f"{n} ({s})" for n, s in manifest))
    print("Source: Poly Haven (https://polyhaven.com) — licence CC0.")


if __name__ == "__main__":
    main()
