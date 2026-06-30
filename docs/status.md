# Komorebi — status

Atmospheric first-person 3D exploration. Godot 4.7 Forward+ desktop (Win/Mac/Linux),
free on itch.io. Look target: "Green Ash" naturalism + a touch of fantasy-zen magic.
Migrated from the Three.js prototype (parent repo). Spec:
`docs/superpowers/specs/2026-06-30-godot-migration-roadmap-design.md`.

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
1. Player health + "ki pulse" attack + crosshair.
2. Spirit enemy: floating wisp, wanders, chases when near, damages on contact, dies to
   ki (poof). Few individual nodes (AI, not MultiMesh).
3. NPC + dialogue + a first quest; quest tracker in HUD.
4. Discovery content: stone lanterns (tōrō), pagoda, shrines as POIs; discovery counter.
5. Collectibles at hard-to-reach spots for the traversal loop.
6. Save/checkpoint.
7. Release: desktop export presets, itch.io page, butler upload.

Logic (HP/damage/quest state/discovery) → headless tests. Visuals → screenshots.
