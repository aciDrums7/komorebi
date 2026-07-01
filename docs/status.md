# Komorebi — status

Atmospheric first-person 3D exploration. Godot 4.7 Forward+ desktop (Win/Mac/Linux),
free on itch.io. Look target: "Green Ash" naturalism + a touch of fantasy-zen magic.
Migrated from the Three.js prototype (parent repo). Spec:
`docs/superpowers/specs/2026-06-30-godot-migration-roadmap-design.md`.

## Current level, by dimension (assessed 2026-07-01)

Pattern: strong engineering/testing scaffolding, near-zero art/asset/content pipeline.
The look ceiling is "programmer-art procedural" — flat vertex-coloured terrain, quad
grass, cone trees, no textures/models. Symptoms seen in playtest: untextured pale
terrain up close, walk-into-water (no water collision), sparse foliage close-up.

| Dimension | Level (0–10) | Reality |
|---|---|---|
| Engine / tooling | 7 | Godot 4 Forward+, screenshot + layered test loop |
| Gameplay programming | 5 | FP controller, chained-jump, combat, quests, dialogue — decoupled, tested. No collision physics, no save |
| Technical art / shaders | 4 | Grass wind, water, SDFGI/vol-fog/SSR — good for hand-rolled |
| QA / testing | 6 | Unit→e2e suite — strong for solo indie |
| Audio | 3 | Music playlist. No SFX, ambience, spatial sound |
| UI / UX | 3 | Functional HUD/dialogue, programmer-art |
| **3D art / models** | 1 | **All primitives + vertex colours — biggest gap** |
| World / level design | 2 | One procedural biome, one landmark, weak composition |
| Animation / rigging | 0 | No animated characters |
| Narrative | 1 | One NPC, a few lines |
| Build / release | 1 | No export presets, no itch page |
| Marketing | 0 | None |

## Direction v2 (decided 2026-07-01, user) — supersedes "Green Ash"
- **Visual target: RICH STYLIZED** zen (Sable / Journey / Season / Behind the Frame).
  Textured terrain, real low/mid-poly foliage, stylized water w/ depth+foam, strong
  art-directed lighting + colour. NOT photoreal. Achievable solo+AI, ships free.
- **Asset pipeline: CC0 packs + AI → Godot.** Base from free CC0 stylized packs
  (Kenney, Quaternius, KayKit); custom hero pieces via AI (Meshy/Tripo 3D, Blockade
  Skybox, Scenario textures); terrain PBR from Poly Haven / ambientCG; animation from
  Mixamo. Keep Godot + all existing code/tests. Cost $0. NOT a game-gen platform
  (Rosebud/Astrocade rejected — web lock-in, abandons our stack).
- Roadmap to reach it: see the design spec being written in this brainstorm.

## Done
- **Phase 0** harness: Forward+ renders on Metal; screenshot loop (`tools/shoot.sh`,
  windowed) + headless test loop (`tools/test.sh`) proven.
- **Phase 1** world + traversal: `HeightField` autoload (fbm + ridged foothills +
  Monte Pelatos stratovolcano cone + lake basins + spawn finder), chunk-grid terrain,
  first-person chained-jump controller (momentum builds on timed landings).
- **Phase 2** Green-Ash fidelity spike: SDFGI + volumetric fog + SSR + ACES/glow/SSAO
  atmosphere; saturated terrain palette; wind-swept GPU grass; reflective alpine lake;
  stylised conifer forest; drifting komorebi light-motes (the fantasy-zen magic).
- **Phase 3 (in progress)** world dressing: floating vermilion torii framed against
  the peak; look-at POI discovery HUD (BotW/NMS-style naming, headless-tested); music
  director — ONE track at a time (single AudioStreamPlayer), 4-track OST playlist.

## Decisions
- Engine: Godot 4 Forward+ DESKTOP (web export can't do the volumetrics/SDFGI/SSR). Free/OSS.
- Audio: strictly one track at a time — guaranteed by a single player. (User hard rule.)
- Fidelity: not constrained to low-poly. "Green Ash + fantasy-zen". (User.)
- Name: "Monte Pelatos" (was fujizen). (User.)

## Direction (decided 2026-06-30, user)
- **Light combat.** Mostly peaceful; hostile spirits/creatures + a simple player
  attack ("ki pulse"). Stakes without becoming an action game. Keep the zen tone.
- **All three core loops:**
  1. Discovery — find + name scattered POIs (torii, lanterns, pagoda, shrines), reach
     the summit; track discovery %.
  2. Traversal challenge — chained-jump momentum to reach hard places / collectibles.
  3. NPC quests — NPCs give objectives (fetch/reach/restore/cleanse), WoW/D&D-lite.

## Build order (slices, each committed)
1. ~~Player health + ki pulse + crosshair~~ DONE.
2. ~~Spirit enemy (wander/chase/contact-damage/poof)~~ DONE.
3. ~~NPC hermit + dialogue + first quest 'cleanse spirits' + quest tracker~~ DONE.
4. Discovery content: stone lanterns (tōrō), pagoda, shrines as POIs; discovery counter.
5. Collectibles at hard-to-reach spots for the traversal loop.
6. Save/checkpoint.
7. Release: desktop export presets, itch.io page, butler upload.

Logic (HP/damage/quest state/discovery) → headless tests. Visuals → screenshots.
