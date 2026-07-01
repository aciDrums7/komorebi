# Assets manifest

All third-party assets here are **CC0** (public domain) unless noted. Re-fetch/verify
with `tools/fetch_assets.py`.

## Terrain textures — Poly Haven (CC0)
Source: https://polyhaven.com · Licence: CC0 · 1K JPG (albedo / normal[nor_gl] / rough).

| Local | Poly Haven slug | Use |
|---|---|---|
| `terrain/grass/` | `leafy_grass` | meadow / low elevation |
| `terrain/rock/`  | `aerial_rocks_02` | cliffs / steep slopes |
| `terrain/sand/`  | `coast_sand_01` | shoreline |
| `terrain/snow/`  | `snow_02` | peak |

Consumed by the triplanar terrain material (`world/terrain.gdshader`), blended by
height + slope (mirrors the old vertex-colour bands), tinted by the art-directed
vertex colour.
