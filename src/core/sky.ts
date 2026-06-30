import {
  Mesh,
  SphereGeometry,
  ShaderMaterial,
  MeshBasicMaterial,
  BackSide,
  Color,
  Vector3,
} from 'three';

// Gradient: warm gold horizon (#e7d6a8) → soft teal-blue zenith (#bcd0c8).
// Matches SKY_COLOR in scene.ts. fog:false keeps it crisp at any distance.
const vertexShader = /* glsl */ `
  varying vec3 vWorldPos;
  void main() {
    vec4 worldPos = modelMatrix * vec4(position, 1.0);
    vWorldPos = worldPos.xyz;
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
  }
`;

const fragmentShader = /* glsl */ `
  varying vec3 vWorldPos;
  void main() {
    // y in [-900,900] → t in [0,1]
    float t = clamp(vWorldPos.y / 900.0 * 0.5 + 0.5, 0.0, 1.0);
    vec3 horizon = vec3(0.906, 0.839, 0.659); // #e7d6a8
    vec3 zenith  = vec3(0.737, 0.816, 0.784); // #bcd0c8
    gl_FragColor = vec4(mix(horizon, zenith, t), 1.0);
  }
`;

export function createSky(): Mesh {
  const geo = new SphereGeometry(900, 32, 16);
  const mat = new ShaderMaterial({
    vertexShader,
    fragmentShader,
    side: BackSide,
    fog: false,
    depthWrite: false,
  });
  const sky = new Mesh(geo, mat);
  sky.renderOrder = -1;
  return sky;
}

// Sun disc placed along the DirectionalLight direction (-180, 120, 90) * ~700.
// Bloom will inflate it into a proper golden-hour glow.
const SUN_DIR = new Vector3(-180, 120, 90).normalize();

export function createSun(): Mesh {
  const geo = new SphereGeometry(36, 24, 16);
  // fog:false — at 700 units the scene fog would otherwise erase it before bloom.
  const mat = new MeshBasicMaterial({ color: new Color('#fff6e0'), fog: false });
  const mesh = new Mesh(geo, mat);
  mesh.position.copy(SUN_DIR.clone().multiplyScalar(700));
  return mesh;
}
