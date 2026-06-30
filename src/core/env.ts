import {
  WebGLRenderer,
  Texture,
  PMREMGenerator,
  EquirectangularReflectionMapping,
} from 'three';
import { RGBELoader } from 'three/addons/loaders/RGBELoader.js';

// Loads a free CC0 Poly Haven HDRI and returns a prefiltered (PMREM) environment
// map. Deliberately does NOT touch scene.environment — applied scene-wide a real
// HDRI flattens the stylized gold/emerald palette. Instead the returned map is
// set only on the metallic/reflective GLB props (brass lanterns, wet rocks), so
// they gleam realistically while the hand-tuned world keeps its look. $0.
const HDRI_URL = '/hdri/qwantani_dawn_puresky_1k.hdr';

export async function loadEnvMap(renderer: WebGLRenderer): Promise<Texture> {
  const hdr = await new RGBELoader().loadAsync(HDRI_URL);
  hdr.mapping = EquirectangularReflectionMapping;
  const pmrem = new PMREMGenerator(renderer);
  const envMap = pmrem.fromEquirectangular(hdr).texture;
  pmrem.dispose();
  hdr.dispose();
  return envMap;
}
