# Komorebi 木漏れ日

> *komorebi — la luce fra gli alberi* (sunlight filtering through the trees)

An atmospheric first-person 3D exploration game — a zen walk around Monte Pelatos:
a dawn lake, a floating torii, drifting spirits to calm, wisps to gather, and a
summit to climb. Built in **Godot 4.7** (Forward+), desktop (macOS / Windows / Linux).
Work in progress — not yet released. *Less is more.*

> Migrated from an earlier Three.js/TypeScript prototype (kept in git history).

## Run it (macOS / Linux / Windows)

You need **Godot 4.7** (stable). On macOS: `brew install godot` or grab it from
<https://godotengine.org/download>.

**From source (easiest — no build step):**

```bash
godot --path godot          # launches the game from the project folder
```

Or open `godot/project.godot` in the Godot editor and press ▶ (top-right).

**Controls:** `WASD` move · mouse look (click to capture) · `Space` jump — time your
landings to chain higher jumps · `Shift` sprint · left-click ki-pulse (calm spirits) ·
`E` talk to NPCs · `Esc` pause / settings.

## Develop

```bash
godot/tools/test.sh          # test suite (unit + in-engine e2e). Must print ALL TESTS PASS
godot/tools/shoot.sh out.png # render one frame to a PNG (visual check)
```

Build desktop binaries + publish: see [`docs/RELEASE.md`](docs/RELEASE.md).
Status, roadmap, and design specs live in [`docs/`](docs/).

## Layout

```
godot/
  world/    terrain, water, grass, trees, spirits, wisps, landmarks, NPCs (+ autoloads)
  player/   first-person chained-jump controller
  core/     autoloads: Audio, Sfx, Settings, Save, Quests, Dialogue + HUD, menus, director
  tests/    test_*.gd (unit) + e2e.gd (in-engine integration)
  tools/    test.sh, shoot.sh, export.sh, install_templates.sh
docs/       status, release guide, design specs
```

## Audio (for collaborators)

Music is a single-track-at-a-time playlist — `godot/core/audio.gd`, tracks under
`godot/audio/music/*.ogg`. Sound effects are synthesised in code (`godot/core/sfx.gd`),
so no SFX files are needed. To add or swap music, drop `.ogg` files in
`godot/audio/music/` and list them in `core/audio.gd` (`TRACKS`).

## Credits

Terrain textures + dawn sky HDRI: [Poly Haven](https://polyhaven.com) (CC0).
Everything else procedural. Engine: [Godot](https://godotengine.org) (MIT).
