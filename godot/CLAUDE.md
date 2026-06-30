# Komorebi (Godot 4.7) — agent working notes

Godot 4.7 Forward+ desktop game (Windows + macOS, Linux free), shipped free on
itch.io as a download. Atmospheric first-person 3D exploration. Look: "Green Ash"
naturalism + a touch of fantasy-zen magic. Migrated from the Three.js prototype in
the parent repo. Full design: `../docs/superpowers/specs/2026-06-30-godot-migration-roadmap-design.md`.

## The agent loop (how to verify your own work)
- **Logic** → headless tests: `tools/test.sh` (runs `tests/test_*.gd`, exit code =
  failures). Add a `test_*.gd` (extends `SceneTree`) for every non-trivial system.
- **Visuals** → screenshot: `tools/shoot.sh [out.png]`. This runs the game
  **windowed** (Metal needs a GPU context — `--headless` disables rendering) and
  the scene's `--screenshot <path>` handler captures the viewport, then quits.
  Read the PNG back to verify. This is the Godot equivalent of the web Playwright
  loop.
- Binary: `/opt/homebrew/bin/godot` (4.7 stable). Export templates installed in
  Phase 0 for desktop builds.

## Architecture rules (HARD — preserves AI productivity at scale, per METR)
- **Small, decoupled scenes/scripts.** One scene = one responsibility, narrow
  script API, communicate by **signals** and thin autoload singletons. No
  god-objects. Files small enough to hold in context.
- Code-first: build scenes in GDScript where practical (agent-friendly) rather than
  hand-authoring large `.tscn` by hand; keep `.tscn` minimal (root + script).
- Mirror the proven web structure: `world/` (HeightField autoload, Terrain, Water,
  Grass/Scatter, Landmarks, Props, Pois), `player/`, `core/` (WorldEnvironment,
  Audio, Hud), `main.tscn` + thin `Main.gd`.
- GDScript: typed (`: Type`), tabs (Godot convention), `snake_case`.

## What NOT to do
- Don't run `--headless` for screenshots (no rendering → black/empty).
- Don't couple systems through direct cross-node reaches; use signals/autoloads.
- Don't hand-edit `.godot/` (generated cache, git-ignored).
- Don't target web features (this is Forward+ desktop; volumetrics/SDFGI/SSR are ON).

## Modules (current)
- `world/height_field.gd` (autoload `HeightField`) — terrain oracle.
- `world/pois.gd` (autoload `Pois`) — look-at discovery registry.
- `world/terrain.gd` — chunk-grid vertex-coloured mesh.
- `world/water.gd` — reflective lake plane (SSR).
- `world/grass.gd` — wind-swept GPU grass MultiMesh.
- `world/trees.gd` — conifer forest MultiMesh.
- `world/motes.gd` — drifting light-dust GPUParticles.
- `world/landmarks.gd` — torii gate; registers POIs.
- `core/hud.gd` — discovery label.
- `player/player.gd` — FP chained-jump controller.
- `Main.gd` — assembles environment (SDFGI + volumetric fog + SSR + ACES/glow/SSAO)
  and the world.

## Status
- Phase 0 (setup + harness): done.
- Phase 1 (height field + terrain + FP chained-jump controller): done.
- Phase 2 (Green-Ash fidelity spike: atmosphere, saturated terrain, wind grass,
  reflective lake, conifer forest, fantasy-zen light-motes): done.
- Phase 3 (world dressing) IN PROGRESS: floating torii + look-at POI HUD done.
  Next: audio (ONE track at a time — hard requirement), more landmarks/props,
  then make-it-a-game core loop.
