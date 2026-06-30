#!/usr/bin/env python3
"""Refetch the free CC0 assets used by Komorebi (git-ignored to keep the repo
light). Run: python3 scripts/fetch-assets.py

Source: Poly Haven (https://polyhaven.com) — all assets CC0. Swap the ids below
for any other Poly Haven asset, or drop your own AI-generated glTF into
public/models/<name>/ and reference it from src/world/props.ts.
"""
import json, os, urllib.request

UA = {"User-Agent": "Mozilla/5.0 KomorebiAssetFetch/1.0"}
ROOT = os.path.join(os.path.dirname(__file__), "..", "public")

HDRIS = ["qwantani_dawn_puresky"]          # used as prop reflections (env map)
MODELS = ["Lantern_01", "coast_rocks_01"]  # hero props


def get(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers=UA))


def save(url, dest):
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with get(url) as r, open(dest, "wb") as f:
        f.write(r.read())
    print("  ", os.path.relpath(dest, ROOT), f"{os.path.getsize(dest)//1024}KB")


def hdri(aid):
    print("HDRI", aid)
    d = json.load(get(f"https://api.polyhaven.com/files/{aid}"))
    u = d["hdri"]["1k"]["hdr"]["url"]
    save(u, os.path.join(ROOT, "hdri", os.path.basename(u)))


def model(aid):
    print("MODEL", aid)
    d = json.load(get(f"https://api.polyhaven.com/files/{aid}"))
    g = d["gltf"]["1k"]["gltf"]
    root = os.path.join(ROOT, "models", aid)
    save(g["url"], os.path.join(root, os.path.basename(g["url"])))
    for rel, info in g.get("include", {}).items():
        save(info["url"], os.path.join(root, rel))


if __name__ == "__main__":
    for a in HDRIS:
        hdri(a)
    for a in MODELS:
        model(a)
    print("done")
