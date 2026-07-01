# Komorebi — status

Atmospheric first-person 3D exploration. Godot 4.7 Forward+ desktop (Win/Mac/Linux),
free on itch.io. Look target: "Green Ash" naturalism + a touch of fantasy-zen magic.
Migrated from the Three.js prototype (parent repo). Spec:
`docs/superpowers/specs/2026-06-30-godot-migration-roadmap-design.md`.

## Current level, by dimension (updated 2026-07-01, post Phases 6/8/9)

Pattern: strong engineering/testing scaffolding; art/asset pipeline bootstrapped
(triplanar PBR terrain, HDRI sky, depth water); game now completable + shippable
(win state, save, menus, settings, verified desktop builds). Remaining gap: real
foliage/prop models, content breadth, SFX/ambience, and the itch.io store page.

| Dimension | Level (0–10) | Reality |
|---|---|---|
| Engine / tooling | 8 | Godot 4 Forward+, screenshot + layered test loop, headless export pipeline verified |
| Gameplay programming | 7 | FP controller, chained-jump, combat, quests, dialogue, wade-block, save/load, win state, all 3 core loops (discovery/traversal-collectibles/NPC) — decoupled, tested |
| Technical art / shaders | 7 | Triplanar PBR terrain, depth water (foam/refraction), HDRI IBL, SDFGI/vol-fog/SSR, wind grass |
| QA / testing | 8 | Unit→e2e suite; wade-block + splat + AI + quest chain + save + win + settings covered |
| Audio | 5 | Music playlist + volume settings; procedural SFX (footstep/ki/poof/chime/click) + looping wind ambience. No footstep-surface variation or spatial water yet |
| UI / UX | 5 | HUD/dialogue + title/pause/settings menus (volume, sensitivity, fullscreen). Still programmer-art |
| **3D art / models** | 2 | Still primitives, but textured; CC0 stylized model packs pending (need manual download) |
| World / level design | 4 | One biome + torii/pagoda/lantern POIs, textured; koi ambient life; 14 collectible wisps scattered island-wide (some on high ground). No biome variation yet |
| Animation / rigging | 1 | Procedural koi/motes/wind; no rigged characters |
| Narrative | 2 | Two NPCs (hermit: cleanse quest; monk: summit-ascent quest), dialogue; light lore |
| Build / release | 7 | Win/Mac/Linux export presets + build scripts; all three verified to produce binaries. Needs itch page + butler key (user) |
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
- **Phase 6** core-loop closure: POI discovery registry (torii/pagoda/lantern + summit +
  hermit); discovery quest "I Luoghi Sacri"; GameDirector win state (all places found +
  all spirits gone → ending). Game is now completable. Unit + e2e covered.
- **Phase 8** shell systems: save/load (player pose+hp, discovered POIs, quest journal);
  title + pause menus; settings (master/music volume, look sensitivity, fullscreen,
  persisted to user://settings.cfg). test_save + test_settings + e2e round-trips.
- **Phase 7 (audio slice)** procedural SFX: Sfx autoload synthesises WAV clips at boot
  (footstep, ki whoosh, spirit poof, discovery chime, UI click) + a ping-pong-looped
  wind ambience bed; wired to ki/footsteps/dissipation/discovery/menus. e2e covered.
- **Phase 9** release engineering: Win/Mac/Linux export presets; app icon (gold torii
  SVG → .icns); `tools/export.sh` + `tools/install_templates.sh`; all three desktop
  exports verified to produce valid binaries (ELF / universal .app / PE32+). `RELEASE.md`
  documents templates → build → butler → itch.io. Blocked only on the user's itch page +
  BUTLER_API_KEY.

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
- **7 · Feel + audio** — movement/camera tuning; SFX + footsteps + spatial ambience;
  combat feedback; music-scene integration.
- **Content** — 2–3 more quests/NPCs; traversal collectibles; (stylized foliage packs
  if provided).
- **9 · Release finish (user-blocked)** — create the itch.io page, `butler push` each
  channel with the user's BUTLER_API_KEY, trailer/screenshots. See `RELEASE.md`.

### Done since the last roadmap pass
- ~~6 · Content core loop~~ — POIs + discovery tracker + win state shipped (Phase 6).
- ~~8 · Shell systems~~ — save + menus + settings shipped (Phase 8).
- ~~9 · Export presets~~ — desktop build pipeline shipped + verified (Phase 9).

Logic → headless/e2e tests. Visuals → screenshots. Every slice committed + suite green.
