# Komorebi — Rich-Stylized Roadmap (design spec)

Status: approved 2026-07-01. Supersedes the "Green Ash" fidelity target in the
2026-06-30 migration roadmap. This is the source of truth for reaching the shipped
look + game. Progress mirrored in `docs/status.md`.

## 1. Target — "Rich Stylized Zen"

Reference: *Sable*, *Journey*, *Season*, *Behind the Frame*. Stylized-but-gorgeous,
NOT photoreal. "Done" for the look = a screenshot with: textured ground with surface
detail (not flat colour), real foliage silhouettes, water with depth + shoreline foam,
a painterly sky, and art-directed golden light. Cohesive and calm — "less is more".

Non-goals: photoreal PBR, Terrain3D splat sculpting, SpeedTree-grade trees, volumetric
cloud systems. These were the old Green-Ash dream; explicitly dropped as unshippable
solo+AI.

## 2. Principle

We have the engine + systems; we lack assets + art direction. So: don't write more
geometry code — build an **asset pipeline** and pour CC0 + AI content through it. Prove
it on one small area (vertical slice), then replicate the recipe island-wide.

## 3. Asset pipeline — "CC0 packs + AI → Godot" (cost $0)

- **Terrain / surface textures:** Poly Haven + ambientCG (CC0 PBR: albedo/normal/rough/AO).
- **Foliage + props (base):** Quaternius (Ultimate Nature), Kenney, KayKit — CC0 packs.
- **Sky:** Poly Haven CC0 HDRI panoramas (scriptable, painterly) as the sky. (AI skybox
  via Blockade Labs is a later hero option — needs an account, so deferred; not required
  for the slice.)
- **Custom hero pieces (later):** Meshy / Tripo AI 3D — needs an account/API key the user
  supplies; used only for a few hero assets, and only after CC0 covers the base.
- **Animation (later):** Mixamo (needs login) for the hermit; procedural for ambient life
  (koi, petals, banners) needs no account.

**Autonomous constraint:** anything requiring a third-party account (Blockade, Meshy,
Tripo, Mixamo) is deferred until the user provides credentials. The slice + replicate
phases use only scriptable CC0 downloads + procedural shaders/particles, so they run
fully autonomously.

**Repo policy:** downloaded CC0 assets are resized to game resolution (textures ≤1K,
HDRI ≤2K), converted, and committed under `godot/assets/` so the project is
self-contained, tests are reliable, and the build ships from a clone. Every asset is
logged in `godot/assets/ASSETS.md` with source URL + licence. A `tools/fetch-assets.py`
records provenance and can re-fetch.

## 4. Phase 5a — Beauty Vertical Slice: "The Spawn Cove"

Make ONLY the area visible from spawn genuinely beautiful. Deliverable: one screenshot
that reads as rich-stylized zen. That screenshot is the recipe for 5b.

1. **Terrain material** — replace the flat vertex-colour `StandardMaterial3D` with a
   **triplanar PBR** shader: CC0 grass/rock/sand/snow textures blended by the existing
   slope/height rules (vertex colour becomes a tint/weight source). Normal + roughness
   maps kill the plastic look. Triplanar avoids UV stretching on slopes.
2. **Real foliage** — near spawn, replace cone-trees + quad-grass with CC0 stylized
   tree/plant models via MultiMesh + LOD (`visibility_range`); alpha-textured grass
   card instead of a solid quad.
3. **Water + shoreline** — stylized water: depth-based colour (via depth texture),
   shoreline **foam**, refraction, better reflection; and **wade/collision** so the
   player can't walk into deep water (fixes the walk-in bug). Depth threshold gates
   walkable vs blocked.
4. **Sky** — a CC0 HDRI panorama as the sky (painterly dawn), replacing the procedural
   sky for the hero look; keep the warm directional sun + fog.
5. **Ambient life** — one procedural animated element (koi in the shallows OR drifting
   sakura petals OR a shide banner on the torii), shader/particle driven, no assets.
6. **Lighting grade** — art-directed golden-hour tuning (exposure, sun colour/angle,
   fog, glow) for the cove.

## 5. Phases 5b → 9

- **5b · Replicate + biomes** — apply the cove recipe island-wide; art-directed zones
  (bamboo grove, maple/momiji forest, alpine); LOD + performance pass on Metal.
- **6 · Content** — lanterns / pagoda / shrines as POIs; discovery % tracker; 2–3 more
  quests + NPCs; traversal collectibles; animated hermit (Mixamo, when creds given).
- **7 · Feel + audio** — movement/camera tuning; SFX + footsteps + spatial ambience
  (wind, water, birds); combat feedback; music-scene integration.
- **8 · Shell systems** — save/checkpoint; main menu; pause; settings.
- **9 · Release** — Win/Mac/Linux export presets; itch.io page; trailer + screenshots;
  devlog; butler upload.

## 6. Testing — everything battle-tested

The existing two-layer suite (`tools/test.sh`) is the holy suite; every slice extends it.

- **Unit (Layer 1, --script, no autoloads):** pure logic. New for 5a: terrain
  splat-weight function (given height/slope → correct texture weights sum to 1);
  water depth→walkable predicate; foliage placement validity.
- **Integration + E2E (Layer 2, in-engine --test):** boot the real project, simulate
  frames, assert behaviour. New for 5a: player cannot enter deep water (position clamped
  at shore); terrain material + foliage + sky load without error; ambient-life node
  spawns. Extend `e2e.gd`.
- **Visual:** screenshot loop (`tools/shoot.sh`) — the only "does it look right" check;
  read back each slice. Not automatable, but every visual change is screenshot-verified.
- Green suite + clean boot required before every commit (verification-before-completion).

## 7. Guardrails / risks

- **Licensing:** CC0/permissive only; `ASSETS.md` manifest; verify AI-gen commercial
  terms before any paid-tier asset ships.
- **Perf:** stylized = modest poly/texture budgets; MultiMesh + LOD + visibility ranges;
  watch Metal frame time; profile in 5b.
- **Coupling (METR):** keep modules small/decoupled; art swaps must not touch game logic
  (materials/meshes are data, injected into existing world nodes).
- **AI-asset cleanup:** AI 3D often needs decimation/retopo — CC0 packs for the base, AI
  for hero pieces only, and only with user creds.
- **Scope:** finish the vertical slice before replicating; resist breadth until the look
  bar is proven on one screenshot.

## 8. Definition of done (project)

A free itch.io desktop download (Win/Mac/Linux) of a calm rich-stylized zen exploration
game: a textured, foliage-rich island around Monte Pelatos; discovery + traversal + light
combat + a few NPC quests; one-track-at-a-time OST; save; menus; the whole thing green in
the holy test suite and screenshot-verified.
