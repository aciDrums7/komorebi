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

## Open questions (need user)
- **Peaceful vs combat** — user left this undecided originally. Gates NPCs, quests,
  enemy AI, player abilities. Must resolve before building game systems.
- Core goal / win-state of the exploration loop.

## Next (after the fork is decided)
- Phase 4 systems: discovery progress, more landmarks/props (stone lanterns, pagoda),
  player↔water interaction, save/checkpoint.
- Phase 5 make-it-a-game: the chosen core loop.
- Phase 6 release: desktop export presets, itch.io page, butler upload.
