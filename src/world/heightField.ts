import { createNoise2D } from 'simplex-noise';
import { Color } from 'three';

// ---------------------------------------------------------------------------
// heightField — the single source of terrain truth.
// Pure (seeded) functions sampled by terrain, water, scatter, landmarks and the
// player controller. No other module computes elevation. Swapping in true
// infinite streaming later means reusing this same height() unchanged.
// ---------------------------------------------------------------------------

export const WORLD_SEED = 1374; // 木漏れ日

// Deterministic PRNG so the same seed always yields the same world.
function mulberry32(seed: number) {
  let a = seed >>> 0;
  return () => {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const rng = mulberry32(WORLD_SEED);
const noiseBase = createNoise2D(rng);
const noiseRidge = createNoise2D(rng);
const noiseDetail = createNoise2D(rng);

export const WATER_LEVEL = 0;

// --- Mount Fuji preset ------------------------------------------------------
// A single dominant, near-symmetric stratovolcano south of spawn: the sacred
// mountain that anchors the vista and pulls the player forward, echoing the
// Fuji Five Lakes. Snow cap, concave flanks, a hint of crater.
export const FUJI_CENTER_X = 0;
export const FUJI_CENTER_Z = -180;
const FUJI_BASE_RADIUS = 155;
const FUJI_HEIGHT = 132;

function fujiCone(x: number, z: number): { add: number; mask: number } {
  const dx = x - FUJI_CENTER_X;
  const dz = z - FUJI_CENTER_Z;
  const d = Math.sqrt(dx * dx + dz * dz);
  const t = Math.max(0, 1 - d / FUJI_BASE_RADIUS); // 0 at base .. 1 at axis
  if (t <= 0) return { add: 0, mask: 0 };
  let profile = Math.pow(t, 1.55); // concave volcanic flank
  if (t > 0.93) profile -= (t - 0.93) * 2.2; // crater dimple
  return { add: profile * FUJI_HEIGHT, mask: t };
}

// Summit elevation, for placing the landmark beam.
export function fujiSummitY(): number {
  return height(FUJI_CENTER_X, FUJI_CENTER_Z);
}

// Multi-octave fractal terrain (rolling land, lakes, rivers, foothills) with the
// Fuji cone layered on top. Low basins fall below WATER_LEVEL; the cone breaks
// the treeline into rock and snow.
export function height(x: number, z: number): number {
  // Broad continental shape (gentle hills and valleys).
  let h = 0;
  let amp = 1;
  let freq = 0.0045;
  let norm = 0;
  for (let o = 0; o < 4; o++) {
    h += noiseBase(x * freq, z * freq) * amp;
    norm += amp;
    amp *= 0.5;
    freq *= 2.0;
  }
  h /= norm; // -1..1

  // Ridged octave for foothill spines.
  const r = 1 - Math.abs(noiseRidge(x * 0.006, z * 0.006));
  const ridge = Math.pow(r, 3);

  let base = h * 20 + ridge * ridge * 30 * Math.max(0, h);

  // Carve gentle basins a touch deeper so water reads as lakes, not puddles.
  if (base < 2) base -= (2 - base) * 0.6;

  // Fuji cone, with surface noise damped toward the smooth snowfields up top.
  const cone = fujiCone(x, z);
  const detail = noiseDetail(x * 0.05, z * 0.05) * 1.4 * (1 - 0.75 * cone.mask);

  return base + cone.add + detail;
}

// Approximate slope (0 flat .. ~1 steep) via finite differences.
export function slope(x: number, z: number): number {
  const e = 1.5;
  const hx = height(x + e, z) - height(x - e, z);
  const hz = height(x, z + e) - height(x, z - e);
  return Math.min(1, Math.sqrt(hx * hx + hz * hz) / (e * 2) * 0.5);
}

// Palette — emerald, gold shore, slate rock, pale snow. Steep ground turns
// rocky regardless of altitude.
const C_SHORE = new Color('#d8b777');
const C_GRASS_LOW = new Color('#2f8f6b');
const C_GRASS_HIGH = new Color('#1f6b4a');
const C_ROCK = new Color('#6a6f63');
const C_SNOW = new Color('#e8efe9');
const _c = new Color();

export function colorAt(x: number, z: number, y: number, out: Color): Color {
  const s = slope(x, z);
  if (y < WATER_LEVEL + 1.4) {
    out.copy(C_SHORE);
  } else if (y < 16) {
    out.copy(C_GRASS_LOW).lerp(C_GRASS_HIGH, Math.min(1, (y - 1.4) / 18));
  } else if (y < 38) {
    out.copy(C_GRASS_HIGH).lerp(C_ROCK, (y - 16) / 22);
  } else if (y < 52) {
    out.copy(C_ROCK).lerp(C_SNOW, (y - 38) / 14);
  } else {
    out.copy(C_SNOW);
  }
  // Steep faces lean rocky.
  if (s > 0.55 && y > WATER_LEVEL + 1.4) {
    out.lerp(_c.copy(C_ROCK), Math.min(0.85, (s - 0.55) * 1.6));
  }
  return out;
}

// Integer-coordinate hash → deterministic [0,1). Used for scatter & landmarks.
export function hash2(ix: number, iz: number): number {
  let n = (ix * 374761393 + iz * 668265263 + WORLD_SEED * 982451653) | 0;
  n = (n ^ (n >>> 13)) * 1274126177;
  return ((n ^ (n >>> 16)) >>> 0) / 4294967296;
}

// Spawn point — a gentle, dry, open spot biased to the NORTH so that looking
// south frames Mount Fuji across the valley. Memoised and shared: the player
// spawns here and the scatter carves a tree-free clearing around it (no more
// spawning inside a trunk). Deterministic.
export const SPAWN_CLEARING_RADIUS = 14;
let _spawn: { x: number; z: number } | null = null;
export function getSpawn(): { x: number; z: number } {
  if (_spawn) return _spawn;
  let best = { x: 0, z: 30 };
  let bestScore = -Infinity;
  for (let r = 12; r <= 110; r += 8) {
    for (let a = 0; a < Math.PI * 2; a += Math.PI / 12) {
      const x = Math.cos(a) * r;
      const z = Math.sin(a) * r;
      const y = height(x, z);
      if (y < WATER_LEVEL + 2.5 || y > 16) continue; // dry, below treeline
      // Flat ground, mild elevation, and a northward bias for the Fuji vista.
      const score = -slope(x, z) * 6 - Math.abs(y - 6) * 0.2 + z * 0.03;
      if (score > bestScore) {
        bestScore = score;
        best = { x, z };
      }
    }
  }
  _spawn = best;
  return best;
}
