import {
  Scene,
  PerspectiveCamera,
  WebGLRenderer,
  Fog,
  Color,
  HemisphereLight,
  DirectionalLight,
  NoToneMapping,
  SRGBColorSpace,
} from 'three';

// Warm golden-hour atmosphere. Fog far-plane is what makes the finite world read
// as endless: terrain dissolves into haze before its edge is ever visible.
export const SKY_COLOR = new Color('#e7d6a8'); // pale warm gold horizon
export const FOG_NEAR = 40;
export const FOG_FAR = 360;

export interface Stage {
  scene: Scene;
  camera: PerspectiveCamera;
  renderer: WebGLRenderer;
}

export function createStage(mount: HTMLElement): Stage {
  const scene = new Scene();
  scene.background = SKY_COLOR.clone();
  scene.fog = new Fog(SKY_COLOR.clone(), FOG_NEAR, FOG_FAR);

  const camera = new PerspectiveCamera(
    62,
    window.innerWidth / window.innerHeight,
    0.1,
    1200,
  );

  const renderer = new WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio, 1.75));
  renderer.setSize(window.innerWidth, window.innerHeight);
  renderer.outputColorSpace = SRGBColorSpace;
  // Tone mapping is owned by the postprocessing ToneMappingEffect (see
  // core/postprocess.ts); the renderer must stay neutral to avoid double-mapping.
  renderer.toneMapping = NoToneMapping;
  mount.appendChild(renderer.domElement);

  // Soft sky/ground bounce — emerald ground tint lifts the shadows.
  const hemi = new HemisphereLight(0xfff0cf, 0x3a5b46, 0.85);
  scene.add(hemi);

  // Low golden sun raking across the land.
  const sun = new DirectionalLight(0xffd9a0, 1.35);
  sun.position.set(-180, 120, 90);
  scene.add(sun);

  window.addEventListener('resize', () => {
    camera.aspect = window.innerWidth / window.innerHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(window.innerWidth, window.innerHeight);
  });

  return { scene, camera, renderer };
}
