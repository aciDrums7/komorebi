# Komorebi — Design (v1 vertical slice)

Date: 2026-06-30
Status: approved (user delegated full autonomy through implementation)

## Vision
First-person contemplative exploration of an endless-feeling natural world.
Soft, zen, Japanese-inflected. Gold + emerald. Less is more. Walk, discover,
breathe. Soft piano/ambient OST (Einaudi / C418 / Eno). Keyboard + mouse.
Steam-capable later.

The full dream (true-infinite procedural, NPCs, quests, light RPG, combat-maybe)
is the **roadmap**. v1 lays foundations that the roadmap plugs into without rewrite.

## v1 Pillar
Exploration + sense of space. The world pulls you forward; you wander and
discover. No combat, no quests, no NPCs in v1.

## Locked decisions
- **Stack:** Three.js + TypeScript + Vite. Steam later via Tauri/Electron wrap.
- **Camera:** first-person, mounted on a rig (boom arm, distance = 0). Future
  mouse-scroll zoom-out to third person (BG3-style) = increase distance only.
- **World:** large finite, fog hides edges → reads as infinite in one session.
  Terrain built as a **chunk grid** over a pure height function `h(x,z,seed)`.
  v1 renders a fixed N×N grid centered on spawn. True infinite later = enable
  load/unload streaming around the player; height function unchanged.
- **Discovery hook:** luminous **landmarks** (golden light beams on notable
  peaks). Visible from far, draw the player. Extensible: collectibles + a
  zen-mode (HUD off) plug into the same system later.
- **Art:** low-poly flat-shaded. Warm golden directional light (golden hour),
  hemisphere fill. Warm fog. Palette: emerald greens, gold/amber, slate rock,
  pale snow caps, soft water.
- **Audio:** looping OST from `public/audio/ost.mp3` (user supplies). Starts on
  first click (pointer-lock gesture). Graceful no-op if file absent.

## Architecture (units, each one purpose)
- `core/scene.ts` — renderer, sky gradient, fog, hemisphere + golden directional
  light. Exposes scene/camera/renderer + resize.
- `core/audio.ts` — load + loop OST, start on user gesture, master volume.
- `core/hud.ts` — minimal overlay: start prompt, soft vignette, zen toggle (Z)
  hides all UI. No clutter.
- `world/heightField.ts` — pure `height(x,z)` (multi-octave simplex, seeded) +
  biome/colour helpers + water level constant. Single source of terrain truth.
- `world/terrain.ts` — ChunkManager: builds N×N chunk meshes from the height
  field, flat-shaded, vertex-coloured by elevation/slope. Fixed grid in v1;
  designed for future streaming.
- `world/water.ts` — translucent plane at water level, gentle vertex ripple.
- `world/scatter.ts` — instanced low-poly trees/rocks placed deterministically
  per chunk on suitable (grass, gentle slope) cells.
- `world/landmarks.ts` — deterministic landmark sites at prominent peaks;
  vertical additive light beam + base marker. Intensifies near the player.
- `player/controller.ts` — pointer-lock mouse-look + WASD (look-relative),
  sprint, gravity, terrain-follow (eye height above sampled ground), gentle
  jump. Owns the camera rig (boom dist=0 now).
- `main.ts` — wires units, fixed-step update loop, render.

## Data flow
heightField is the shared oracle. terrain, water, scatter, landmarks, and the
player controller all sample it — no duplicated terrain math, no desync.
Player position → ChunkManager (future: which chunks to stream) and landmarks
(proximity intensity). Render each frame.

## Non-goals (v1)
Multiplayer, save/load, settings menu, NPCs, quests, combat, true streaming,
mobile. All deferred to roadmap; foundations present.

## Success criteria
- `npm run dev` opens a walkable world.
- Click → pointer lock + music. WASD + mouse explore. Shift sprint, Space jump.
- Visible terrain variety (water, grass, rock, snow), trees, fog horizon.
- At least one golden landmark beam visible from distance, reachable.
- Z toggles a zen (no-HUD) mode.
- Holds a smooth frame rate on a laptop (instancing + fog cull + modest grid).

## Roadmap (post-v1, not built now)
Infinite streaming · third-person zoom · collectibles & light RPG/quests · NPCs
(friendly/hostile, D&D/WoW-style) · biomes & weather · day/night · Tauri Steam build.
