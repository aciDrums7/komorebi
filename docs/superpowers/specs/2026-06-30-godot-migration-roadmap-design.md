# Komorebi → Godot 4: migration & ship-it roadmap (design)

Date: 2026-06-30
Status: direction approved (engine = Godot 4); spec under user review
Backed by: deep-research 2026-06-30 (16 verified claims, 9 refuted) — see "Sources"

## Decision
Migrate the Komorebi prototype from Three.js/web to **Godot 4** (latest stable
4.6, MIT, free), build it into a finished free single-player atmospheric 3D
exploration game, and ship it on **itch.io** as a browser-playable HTML5 build.
Work AI-first: Claude Code does most implementation autonomously.

**Why Godot over staying on Three.js** (both are top-tier for AI-agent solo dev):
Godot is a real engine — physics, scene/node composition, animation, audio buses,
UI, multi-platform export — so we stop hand-rolling engine systems (which is where
a web build hits the coupling wall sooner). Its project files (`.tscn`, `.gd`,
`project.godot`) are plain text and it runs `--headless` from the CLI, so an agent
can read→edit→build→verify. The user chose to invest in the SOTA engine now and
learn it, rather than cap this game at the web ceiling.

## Hard constraints (verified — do not design around wishful versions)
- **Web export is WebGL 2.0 only** (Compatibility renderer; no Forward+/Mobile, no
  WebGPU yet). Design the look within Compatibility-renderer limits.
- **Use single-threaded web export** (Godot 4.3+). itch.io does not serve the
  COOP/COEP headers that multi-threaded `SharedArrayBuffer` builds need. Tradeoff:
  minor audio degradation on some hardware — acceptable, and the safer default.
- **Target Chromium + Firefox.** Safari has known WebGL 2.0 issues.
- **The "live-debug MCP" loop is a myth.** Verified-refuted: no Godot MCP reliably
  "runs code in the live game and returns values / captures the debugger." The
  agent verify-loop is closed the way we already do it on web: **headless test
  scripts + screenshots + CI** — NOT a magic MCP. MCP servers are still useful for
  scene authoring + screenshot capture (~150–175 tools across competing servers),
  but they are an accelerator, not the loop.
- **itch.io `butler` is not automatic** in godot-ci templates — it needs a manual
  `BUTLER_API_KEY` secret + a deploy step we add ourselves.
- **AI productivity inverts on big, tightly-coupled codebases** (METR RCT: −19% on
  mature repos; net-negative range in a Feb-2026 follow-up). Mitigation is
  architectural: keep GDScript modules **small and decoupled** (scene composition,
  signals, autoload singletons with narrow APIs) so the agent keeps winning past
  ~10k LOC. This is the single most important design principle here.
- **itch.io web build is non-negotiable for reach** — browser-playable converts
  ~6× more viewers than download-only (≈37% vs 6%).

## AI-agent workflow harness (how Claude Code operates Godot autonomously)
The loop, mirroring what already works for the web build this session:
1. **Edit** `.gd` / `.tscn` / `.gdshader` as text (direct file edits).
2. **Build/run headless**: `godot --headless --path . --script res://tests/<x>.gd`
   for logic tests (GDScript extending `SceneTree`); `--export-release "Web"` for
   the itch.io build.
3. **Verify**: headless test assertions + **screenshots** (via a small in-engine
   screenshot script, or a Godot MCP server's capture tool) read back by the agent,
   exactly like the Playwright screenshots we use now.
4. **CI**: a `barichello/godot-ci` Docker image + GitHub Actions job exports Web on
   push and (with a `BUTLER_API_KEY` we configure) pushes to itch.io via `butler`.
Supporting files: a project `CLAUDE.md` (architecture, naming, "what NOT to do"),
a Godot Skill, and an optional MCP server (evaluate Coding-Solo vs tugcantopaloglu
vs mkdevkit for stability in long autonomous sessions).

## Target architecture in Godot (decoupled by design)
Keep the proven structure of the web build, re-expressed as Godot scenes/nodes:
- `world/` — `HeightField` (autoload, pure seeded noise via `FastNoiseLite`),
  `ChunkManager` (terrain `MeshInstance3D` grid), `Water`, `Scatter`
  (`MultiMeshInstance3D`), `Landmarks`, `Props` (glTF imports), `Pois`.
- `player/` — `Player` scene: `CharacterBody3D` + camera rig (spring-arm ready for
  the BG3 zoom), the chained-jump momentum controller.
- `core/` — `Sky`/environment (`WorldEnvironment`), `Audio` (audio buses + the
  one-at-a-time playlist), `Hud` (`Control` nodes: POI label, combo, zen toggle).
- `main.tscn` — wiring; `Main.gd` thin.
Each is one scene with a narrow script API and signals — small files the agent can
hold in context (the METR mitigation).

## Migration map: Three.js Komorebi → Godot 4
| Web piece | Godot path | Effort |
|---|---|---|
| `heightField.ts` (simplex fbm + Fuji cone) | GDScript + `FastNoiseLite` | rewrite (logic ports cleanly) |
| Chunk terrain (flat-shaded vertex colours) | `ArrayMesh` / `MeshInstance3D` + shader | rewrite |
| Water ripple (vertex shader) | `.gdshader` | rewrite (GLSL → Godot shader lang) |
| Scatter (InstancedMesh) | `MultiMeshInstance3D` | rewrite (concept maps 1:1) |
| Trees/rocks/pagoda/torii/lantern (GLB + CC0) | glTF import (Godot imports glTF natively) | **reuse assets** |
| HDRI env (PMREM, props-only) | `WorldEnvironment` + per-material; native HDRI import | rewrite, simpler |
| FP controller + chained-jump momentum | `CharacterBody3D` + `move_and_slide` | rewrite (logic ports) |
| POI look-at discovery + HUD | `Control` UI + camera math | rewrite |
| Postprocessing (bloom/SMAA/vignette/ACES) | `WorldEnvironment` glow + built-ins | **simpler** (engine built-in) |
| OST playlist, zen mode | `AudioStreamPlayer` + buses | rewrite (easier) |
Assets (GLB, HDRI, audio) carry over unchanged. Logic ports conceptually; shaders
need real rewrites (open question: fidelity parity under Compatibility renderer).

## Disciplines map (reference — the gamedev equivalent of UX/FE/BE/infra)
Game & systems design · gameplay programming · level/world design · 3D art ·
animation/rig · technical art/shaders · audio (music/SFX; FMOD/Wwise only if
needed) · UI/UX · narrative · QA/playtest · build/release · distribution ·
marketing/community. Two survey-backed truths: **scope creep is the #1 solo-dev
killer**, and **asset management (AI/CC0, not hand-made-everything) is the
finish-vs-abandon differentiator**.

## AI-per-task pipeline (free-first)
Code = Claude Code (+CLAUDE.md/Skills/MCP). 3D = Meshy/Tripo/Rodin/Hunyuan3D/
TRELLIS. Rig/anim = Mixamo/Cascadeur/DeepMotion. 2D/UI = Leonardo/Scenario/Layer.
Texture/HDRI = Poly Haven/ambientCG. Audio = Suno/Udio/ElevenLabs/Stable Audio.
Marketing = AI trailer/store-page. Full detail: `docs/assets-pipeline.md`.

## Roadmap (milestones)
- **Phase 0 — Setup.** Install Godot 4.6 + export templates; new Godot project +
  `CLAUDE.md` + Godot Skill; pick/wire an MCP server; headless screenshot + test
  harness; Web export + local serve verified. Exit: empty scene screenshots green.
- **Phase 1 — Terrain & traversal (the feel).** Port height field + chunk terrain
  + water; `CharacterBody3D` FP controller + chained-jump momentum; camera rig.
  Exit: walk/leap a procedural island, screenshot-verified.
- **Phase 2 — World dressing.** Scatter (MultiMesh trees/rocks), Monte Pelatos
  cone, glTF props (pagoda/torii/lantern), `WorldEnvironment` sky + glow. Exit:
  the Komorebi vista reproduced in Godot.
- **Phase 3 — Systems.** POI look-at discovery + HUD (label/combo/zen), OST
  playlist, landmark beams. Exit: feature-parity with the current web build.
- **Phase 4 — Make it a game.** The core loop beyond walking: light discovery/
  collectible goals, a reason to traverse, a soft beginning/"end". Scope-locked.
- **Phase 5 — Polish.** Audio mix, transitions, options menu, performance under
  the Compatibility renderer, web build size.
- **Phase 6 — Release.** itch.io page, HTML5 embed, screenshots/GIF/trailer,
  devlog, tags, community post. CI auto-deploy via butler.

## itch.io release checklist
Single-threaded Web export · embed sized + "click to start" (pointer-lock/audio
gesture) · page: cover + 3–5 screenshots + GIF + short trailer · clear tags/genre ·
free (optional "pay what you want") · devlog post · cross-post (r/godot, r/
IndieGames, itch communities) · butler CI deploy with `BUTLER_API_KEY`.

## Risks & mitigations
- **Coupling wall (METR)** → small decoupled scenes/scripts, signals, narrow APIs.
- **Shader fidelity under Compatibility/WebGL2** → validate the look early
  (Phase 2); accept stylized-not-photoreal.
- **Web export quirks (single-thread audio, Safari)** → test Chromium/Firefox;
  ship single-threaded.
- **Learning Godot** → AI-assisted, but the user reviews architecture decisions.
- **Scope creep** → Phase 4 is scope-locked; cut before adding.

## Open questions (carry into planning)
1. Does Komorebi's shader/look survive the Compatibility (WebGL2) renderer, or do
   we restyle for it?
2. Which Godot MCP server is most stable for long autonomous sessions (or skip MCP
   and rely on CLI + screenshots only)?
3. Which AI 3D generators import into Godot without manual retopology?
4. Core-loop design for Phase 4 — what makes it a *game*, not just a walk? (Its own
   brainstorm.)

## Sources (verified)
Godot MCP servers (Coding-Solo / tugcantopaloglu / mkdevkit), godot-agent (gda),
godot-ci (barichello), Godot web-export docs (4.6), METR RCT (2025-07),
HowToMarketAGame itch benchmark (2025-05), chierhu first-principles AI-gamedev
analysis. Full list in the deep-research output.
