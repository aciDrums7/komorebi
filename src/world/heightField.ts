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

// Multi-octave fractal terrain. Large rolling features + ridged mountains +
// fine detail. Tuned so low basins fall below WATER_LEVEL (lakes / rivers) and
// a few peaks break the treeline into bare rock and snow.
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

  // Ridged octave for mountain spines.
  const r = 1 - Math.abs(noiseRidge(x * 0.006, z * 0.006));
  const ridge = Math.pow(r, 3);

  // Combine: base sets land/water, ridge lifts highlands.
  let elevation = h * 22 + ridge * ridge * 48 * Math.max(0, h);

  // Fine surface detail.
  elevation += noiseDetail(x * 0.05, z * 0.05) * 1.4;

  // Carve gentle basins a touch deeper so water reads as lakes, not puddles.
  if (elevation < 2) elevation -= (2 - elevation) * 0.6;

  return elevation;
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
