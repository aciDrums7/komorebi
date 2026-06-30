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

## Status
Phase 0 (setup + harness) done: Forward+ renders, screenshot + headless-test loops
proven. Next: Phase 1 (height field + terrain + FP controller + chained jump).
