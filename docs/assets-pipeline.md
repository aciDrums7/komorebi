# Asset pipeline — all free, higher-fidelity

Komorebi is a stylized world, but the **hero assets (characters, props, icons)
do not have to be low-poly**. The pattern: keep the hand-tuned stylized terrain
+ trees for the mass (cheap, infinite-friendly), and drop in high-fidelity GLB
props/characters as accents. Everything below has a **free tier or is fully
free**.

## How an asset gets into the game

Every tool here exports **glTF/GLB**, which loads through `src/world/props.ts`:

```ts
const gltf = await new GLTFLoader().loadAsync('/models/<name>/<name>.gltf');
place(group, gltf.scene, x, z, targetHeightInUnits, rotationY);
```

`place()` **normalises to a target height** (photoscans & AI exports ship at
unpredictable scale — measure, then fit) and seats the model on the terrain.
Static props → clone a few; characters → keep one and drive an `AnimationMixer`.

Reflections: pass the shared `envMap` (from `core/env.ts`, a CC0 HDRI) to
`applyEnvMap()` so metal/glass gleams — **on the props only**, never scene-wide
(a real HDRI as `scene.environment` flattens the stylized palette).

## Free tools by layer

### 3D models (characters, props, objects)
- **Meshy** — free 200 credits/mo. Text/image→3D + PBR + **auto-rig + animation**
  + GLB export. Best free all-rounder. (Image input beats text.)
- **Luma Genie** — generous free text-to-3D, good for prototyping.
- **TRELLIS.2** — free, MIT, **self-host on Apple Silicon** (~60s/gen). Image→3D.
- **Hunyuan3D** — open weights, free **self-host**; production GLB + PBR, has a
  low-poly mode.
- **Tripo** — free limited tier; cleanest topology.

### Rigging + animation (for characters)
- **Mixamo** (Adobe) — 100% free: auto-rig + huge humanoid animation library →
  FBX/GLB. The fastest path to a walking character.
- **AccuRig** (Reallusion) — free, best-quality free auto-rig.
- **Cascadeur** — free tier; physics-assisted keyframe animation (AutoPosing).
- **DeepMotion / Move One** — video→3D mocap, limited free tier.

### 2D (icons, UI, sprites, key art)
- **Leonardo.Ai** — free daily tokens; versatile 2D + **PBR texture synthesis**.
- **Scenario** / **Layer.ai** — limited free; train on your own art bible for
  on-style consistency (the hard part of AI art). Best once a style is locked.
- **PixelLab / Retro Diffusion** — pixel art + skeleton animation (if ever retro).

### Textures / materials / HDRIs (no AI, just free CC0)
- **Poly Haven** — CC0 PBR textures, 3D models, **HDRIs** (used here for prop
  reflections). Public API, no account. See `scripts/fetch-assets.py`.
- **ambientCG** — CC0 PBR materials.

### Environments / worlds (emerging)
- **Tencent HY-World 2.0** (Hunyuan World) — open-weights 3D scene generation;
  worth watching for world-gen beyond the noise terrain.

## Refetching the CC0 assets

`public/hdri` and `public/models` are git-ignored (binaries). Repopulate with:

```bash
python3 scripts/fetch-assets.py
```

Edit the `HDRIS` / `MODELS` lists in that script to pull different Poly Haven
assets, or just drop an AI-generated `<name>/<name>.gltf` into `public/models/`
and reference it in `src/world/props.ts`.

## Recommended first steps (all free)
1. **Character**: Meshy (free) text/image→rigged character → export GLB →
   `AnimationMixer`. Or Mixamo for rig+animations on any humanoid mesh.
2. **Zen props**: Meshy low-poly or Poly Haven CC0 — stone lanterns, koi, deer,
   shrines, bridges, boats — instanced via `props.ts`.
3. **Icons/UI**: Leonardo (free) for quest markers, inventory, menus; lock a
   style on Scenario/Layer later for consistency.
