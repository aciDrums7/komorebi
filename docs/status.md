# Komorebi — status

Atmospheric first-person 3D exploration. Godot 4.7 Forward+ desktop (Win/Mac/Linux),
free on itch.io. Look target: "Green Ash" naturalism + a touch of fantasy-zen magic.
Migrated from the Three.js prototype (parent repo). Spec:
`docs/superpowers/specs/2026-06-30-godot-migration-roadmap-design.md`.

## Current level, by dimension (updated 2026-07-01, post Phase 5a)

Pattern: strong engineering/testing scaffolding; art/asset pipeline now bootstrapped
(triplanar PBR terrain, HDRI sky, depth water). Remaining gap: real foliage/prop models
and content breadth.

| Dimension | Level (0–10) | Reality |
|---|---|---|
| Engine / tooling | 7 | Godot 4 Forward+, screenshot + layered test loop |
| Gameplay programming | 6 | FP controller, chained-jump, combat, quests, dialogue, water wade-block — decoupled, tested. No save yet |
| Technical art / shaders | 7 | Triplanar PBR terrain, depth water (foam/refraction), HDRI IBL, SDFGI/vol-fog/SSR, wind grass |
| QA / testing | 7 | Unit→e2e suite; wade-block + splat + AI + quest chain covered |
| Audio | 3 | Music playlist. No SFX, ambience, spatial sound |
| UI / UX | 3 | Functional HUD/dialogue, programmer-art |
| **3D art / models** | 2 | Still primitives, but textured; CC0 stylized model packs pending (need manual download) |
| World / level design | 3 | One biome + torii, now textured; koi ambient life. No biome variation yet |
| Animation / rigging | 1 | Procedural koi/motes/wind; no rigged characters |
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
- **Phase 3** world dressing: floating vermilion torii framed against the peak; look-at
  POI discovery HUD (BotW/NMS-style naming, headless-tested); music director — ONE track
  at a time (single AudioStreamPlayer), 4-track OST playlist.
- **Phase 4** light combat + NPC/quest: ki pulse, hostile spirits (wander/chase/poof),
  player HP + HUD, hermit NPC + dialogue + first quest, layered test suite (unit + e2e).
- **Phase 5a** beauty vertical slice (the spawn cove): triplanar PBR terrain (Poly Haven
  CC0); depth water (foam/refraction) + shoreline wade-block (tested); CC0 dawn HDRI sky
  + dawn lighting grade; crossed-quad grass; koi ambient life. Rich-stylized dawn vista.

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

## Foliage decision (2026-07-01)
Poly Haven's tree models are PHOTOREAL — off-target for the chosen STYLIZED look, and the
on-target stylized packs (Quaternius/KayKit) aren't scriptable (manual download). So:
keep improved procedural stylized conifers + crossed-quad grass for now; add Quaternius/
KayKit stylized foliage in a later pass when the user can drop the packs in. Records the
"rich stylized, NOT photoreal" call.

## Remaining roadmap (per the rich-stylized spec)
- **5b · Replicate + biomes** — apply the cove recipe island-wide; art-directed zones
  (bamboo grove, maple/momiji, alpine); LOD + perf pass.
- **6 · Content** — lanterns/pagoda/shrines as POIs; discovery % tracker; 2–3 more
  quests/NPCs; traversal collectibles; (stylized foliage packs if provided).
- **7 · Feel + audio** — movement/camera tuning; SFX + footsteps + spatial ambience;
  combat feedback; music-scene integration.
- **8 · Shell systems** — save/checkpoint; main menu; pause; settings.
- **9 · Release** — Win/Mac/Linux export presets; itch.io page; trailer; butler upload.

Logic → headless/e2e tests. Visuals → screenshots. Every slice committed + suite green.
