# Komorebi 木漏れ日

A first-person, contemplative exploration of an endless-feeling natural world.
Soft, zen, Japanese-inflected — gold and emerald, warm golden-hour light, fog
horizons. Walk, discover, breathe. *Less is more.*

> 木漏れ日 (komorebi): sunlight filtering through leaves.

## Run

```bash
npm install
npm run dev      # opens a walkable world at the printed localhost URL
npm run build    # type-check + production build to dist/
```

Optional: drop an ambient loop at `public/audio/ost.mp3` (see that folder's
README). It starts on the first click.

## Controls

- **Mouse** — look (click to capture the pointer)
- **WASD** — move · **Shift** — run · **Space** — jump
- **Z** — zen mode (hide all UI)

## What this is (v1 vertical slice)

The pillar is *exploration + sense of space*. A large procedural world (seeded
multi-octave noise: lakes, rivers, emerald forest, slate peaks, snow) rendered
as a fog-hidden finite grid that reads as endless. Golden light beams on distant
peaks — each marked by a vermilion torii — pull you forward. No combat, quests,
or NPCs yet; those are the roadmap.

## Architecture

One shared oracle, units that each do one thing:

- `world/heightField.ts` — the single source of terrain truth: pure seeded
  `height(x,z)`, slope, palette, hashes. Everything else samples it.
- `world/terrain.ts` — flat-shaded chunk grid (seam ready for streaming).
- `world/water.ts` — translucent rippling sea plane at water level.
- `world/scatter.ts` — instanced low-poly trees & rocks, deterministically placed.
- `world/landmarks.ts` — golden beams + torii; intensify near the player.
- `player/controller.ts` — pointer-lock FP walker on a camera rig (boom = 0 now;
  raise it later for BG3-style third-person zoom).
- `core/scene.ts` · `core/audio.ts` · `core/hud.ts` — atmosphere, OST, overlay.
- `main.ts` — wiring + render loop.

## Roadmap

True infinite chunk streaming · third-person zoom · collectibles & light RPG /
quests · NPCs (friendly / hostile) · biomes, weather, day-night · Tauri build for
Steam. Foundations for all of these are already in place; see
`docs/superpowers/specs/2026-06-30-komorebi-design.md`.
