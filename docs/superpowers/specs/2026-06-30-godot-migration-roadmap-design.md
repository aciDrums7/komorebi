# Komorebi → Godot 4: migration & ship-it roadmap (design)

Date: 2026-06-30
Status: direction approved (Godot 4, **Forward+ desktop**, fidelity target = "Green
Ash"); spec under user review
Backed by: deep-research 2026-06-30 (16 verified claims, 9 refuted) + user's
fidelity reference (Green Ash by Toni Macaroni, Godot 2025 showcase)

## Decision
Migrate Komorebi from Three.js/web to **Godot 4** (latest stable 4.6, MIT, free),
using the **Forward+ renderer**, and build it into a finished free single-player
atmospheric 3D exploration game. **Platform = desktop download** (Windows + macOS
first, Linux for free), published free on **itch.io**. The look aspires to
photoreal-naturalistic ("Green Ash"–level: dense wind-blown grass, LOD conifers,
volumetric clouds, atmospheric haze, naturalistic grading) **with a touch of
fantasy-zen magic** — the realism is the base, but lit with the quiet wonder of
Komorebi: glowing landmarks/torii, drifting light motes, soft gold-hour bloom,
subtle otherworldly calm. Naturalism grounded, magic as the seasoning. Work
AI-first: Claude Code does most implementation autonomously.

**Why Forward+ desktop, not web:** the Green Ash look needs Forward+ features
(volumetric clouds & fog, real-time GI/SDFGI, SSAO/SSR, high-density grass, auto-
exposure) — **none of which exist in Godot's web export** (WebGL2/Compatibility
only). The user chose maximum fidelity over browser reach. Cross-platform desktop
export (Win/Mac/Linux) is one project + export templates — genuinely low effort.

## Hard constraints & honest scope (verified)
- **Forward+ renderer, desktop targets.** Win + macOS are first-class; Linux free.
  Building macOS happens natively on the user's Mac; Windows `.exe` exports from
  the Mac via export templates. macOS code-signing/notarization is **optional** for
  a free itch.io download (users right-click → Open); add later if wanted.
- **Green-Ash fidelity is a STRETCH, built on foundations — not Phase 1.** It is
  heavy technical art: a grass system (MultiMesh/particles + wind shader + LOD),
  quality LOD vegetation, terrain texture splatting/triplanar, volumetric clouds &
  fog, GI (SDFGI or baked), post (glow, SSAO, SSR, color grade, auto-exposure, DOF),
  high-quality assets. AI accelerates shaders/asset-gen/tuning a lot, but reaching
  that bar is iterative work over several phases.
- **The "live-debug MCP loop" is a myth** (verified-refuted). The agent verify-loop
  is **headless GDScript tests + screenshots + CI**, not a magic MCP. For *visual*
  verification, Godot must render: run **windowed** locally on the Mac with a
  viewport→PNG capture script (Godot `--headless` disables rendering, so it's for
  *logic* tests only). MCP servers (~150–175 tools) help with scene authoring +
  screenshot capture but are an accelerator, not the loop.
- **AI productivity inverts on big, tightly-coupled codebases** (METR: −19% on
  mature repos). Mitigation is architectural: **small, decoupled GDScript modules**
  (scene composition, signals, narrow autoload APIs). The #1 design principle here.
- **itch.io `butler` deploy is not automatic** — needs a manual `BUTLER_API_KEY`
  secret + a deploy step we add (now uploading desktop zips, not a web embed).
- **Scope creep is the #1 solo-dev killer**; **asset management (AI/CC0, not hand-
  made-everything) is the finish-vs-abandon differentiator.**

## Look / fidelity target (the "Green Ash" bar)
Foundations first, fidelity layered on:
- **Terrain**: heightmap/`Terrain3D`-style with texture splat + triplanar; natural
  slopes, paths, water.
- **Vegetation**: dense grass (MultiMesh/GPUParticles + wind + distance fade),
  LOD conifers/shrubs; scatter driven by the height field.
- **Sky & atmosphere**: physical sky + **volumetric clouds & fog**, depth haze.
- **Lighting**: directional sun + **SDFGI** (or baked GI) + SSAO/SSR.
- **Post**: glow, color grade (LUT), auto-exposure, optional DOF — Forward+ built-in.
- **Assets**: photoreal-leaning via AI 3D gen + CC0 (Poly Haven/ambientCG); LODs.
Validate the look early on one hillside (a "Green Ash test slope") before scaling.

## AI-agent workflow harness (how Claude Code operates Godot autonomously)
1. **Edit** `.gd` / `.tscn` / `.gdshader` as text.
2. **Logic test**: `godot --headless --path . --script res://tests/<x>.gd`
   (GDScript extending `SceneTree`).
3. **Visual verify**: run windowed via a launcher that captures the viewport to PNG
   on frame N (or an MCP screenshot tool); the agent reads the PNG — same pattern as
   the Playwright screenshots used on the web build this session.
4. **CI**: GitHub Actions exports Win/Mac/Linux on tag and (with `BUTLER_API_KEY`)
   pushes desktop builds to itch.io via `butler`.
Supporting: project `CLAUDE.md` (architecture, naming, "what NOT to do"), a Godot
Skill, optional MCP server (evaluate Coding-Solo / tugcantopaloglu / mkdevkit for
long-session stability).

## Target architecture in Godot (decoupled by design)
- `world/` — `HeightField` (autoload; seeded `FastNoiseLite`), `Terrain`,
  `Water`, `Grass`/`Scatter` (`MultiMeshInstance3D` + GPUParticles), `Landmarks`,
  `Props` (glTF), `Pois`.
- `player/` — `Player` (`CharacterBody3D`) + spring-arm camera rig (FP→BG3 zoom
  ready) + chained-jump momentum controller.
- `core/` — `WorldEnvironment` (sky/clouds/fog/GI/post), `Audio` (buses + one-at-a-
  time playlist), `Hud` (`Control`: POI label, combo, zen).
- `main.tscn` + thin `Main.gd`. Each unit = one scene, narrow API, signals (METR
  mitigation: small files the agent holds in context).

## Migration map: Three.js Komorebi → Godot 4 (Forward+)
| Web piece | Godot path | Effort |
|---|---|---|
| `heightField.ts` (fbm + Monte Pelatos cone) | GDScript + `FastNoiseLite` | rewrite (ports cleanly) |
| Chunk terrain | `Terrain3D`/`ArrayMesh` + splat shader | rewrite (richer) |
| Water | `.gdshader` + reflection probe | rewrite |
| Scatter (InstancedMesh) | `MultiMeshInstance3D` + grass particles | rewrite (concept 1:1) |
| GLB props (pagoda/torii/lantern/rocks) + CC0 | native glTF import | **reuse assets** |
| HDRI env | `WorldEnvironment` + sky; native HDRI | rewrite, simpler |
| FP controller + chained-jump | `CharacterBody3D` + `move_and_slide` | rewrite (logic ports) |
| POI look-at + HUD | `Control` UI + camera math | rewrite |
| Postprocessing (bloom/SMAA/vignette/ACES) | `WorldEnvironment` glow/SSAO/SSR/grade | **simpler + better** |
| OST playlist, zen mode | `AudioStreamPlayer` + buses | rewrite (easier) |
Assets carry over; logic ports conceptually; shaders are real rewrites (Forward+
gives us far more to work with than WebGL2 did).

## Disciplines map (reference)
Game & systems design · gameplay programming · level/world design · 3D art ·
animation/rig · technical art/shaders (the big one for this look) · audio · UI/UX ·
narrative · QA/playtest · build/release · distribution · marketing/community.

## AI-per-task pipeline (free-first)
Code = Claude Code. 3D = Meshy/Tripo/Rodin/Hunyuan3D/TRELLIS. Rig/anim = Mixamo/
Cascadeur/DeepMotion. 2D/UI = Leonardo/Scenario/Layer. Texture/HDRI = Poly Haven/
ambientCG. Audio = Suno/Udio/ElevenLabs/Stable Audio. Marketing = AI trailer/page.
Full detail: `docs/assets-pipeline.md`.

## Roadmap (milestones)
- **Phase 0 — Setup.** Install Godot 4.6 + export templates (Win/Mac/Linux); new
  Forward+ project + `CLAUDE.md` + Godot Skill; pick/wire MCP; windowed screenshot
  + headless test harness; desktop export verified. Exit: empty scene screenshots green.
- **Phase 1 — Terrain & traversal (the feel).** Height field + terrain + water;
  `CharacterBody3D` FP controller + chained-jump momentum; camera rig. Exit: walk/
  leap a procedural island, screenshot-verified.
- **Phase 2 — The Green Ash test slope (fidelity spike).** One hillside taken as
  far as possible: grass+wind, LOD conifers, splat terrain, volumetric sky/clouds/
  fog, SDFGI, post/grade. Exit: a screenshot that reads "naturalistic", proving the
  bar is reachable before scaling.
- **Phase 3 — World dressing at scale.** Apply the Phase-2 fidelity across the
  world; Monte Pelatos, glTF props, landmarks. Exit: the world looks like the spike.
- **Phase 4 — Systems.** POI discovery + HUD, OST, beams — parity with the web build.
- **Phase 5 — Make it a game.** Core loop beyond walking (discovery/collectible
  goals, a reason to traverse, soft begin/end). Scope-locked. (Own brainstorm.)
- **Phase 6 — Polish & release.** Audio mix, options, perf/LOD budget, build size;
  itch.io desktop release.

## itch.io release checklist (desktop)
Export Win + macOS (+ Linux) zips · itch.io page: cover + 5 screenshots + GIF +
trailer · clear tags/genre · free (optional pay-what-you-want) · butler CI deploy
(`BUTLER_API_KEY`) with channels per-OS · "How to run" note (macOS right-click→Open
for unsigned) · devlog + community cross-post (r/godot, r/IndieGames).

## Risks & mitigations
- **Green-Ash fidelity = large technical-art scope** → fidelity spike in Phase 2
  before scaling; accept iteration; lean on AI for shaders/assets; scope-lock.
- **Coupling wall (METR)** → small decoupled scenes/scripts, signals, narrow APIs.
- **Visual verify needs rendering** → windowed run + viewport-PNG capture (not
  `--headless`); logic via headless.
- **macOS distribution** → unsigned ok for free itch.io (right-click→Open); notarize
  later if desired.
- **Scope creep** → Phase 5 scope-locked; cut before adding.

## Open questions (carry into planning)
1. Terrain approach: `Terrain3D` addon vs hand-rolled `ArrayMesh`/heightmap?
2. Grass system: GPUParticles vs MultiMesh + chunked density — which scales to the
   draw distance we want at a good frame rate?
3. Which Godot MCP server is most stable for long autonomous sessions (or skip MCP,
   use CLI + screenshots only)?
4. Phase-5 core-loop design — what makes it a *game*, not just a walk? (Own brainstorm.)

## Sources (verified)
Godot MCP servers (Coding-Solo / tugcantopaloglu / mkdevkit), godot-agent (gda),
godot-ci (barichello), Godot export docs (4.6), METR RCT (2025-07),
HowToMarketAGame benchmark, chierhu AI-gamedev analysis, Green Ash (Toni Macaroni,
Godot 2025 showcase). Full list in the deep-research output.
