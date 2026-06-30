import { Group, Object3D, Box3, Vector3, PointLight, Mesh, MeshStandardMaterial, Texture } from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { height, getSpawn } from './heightField';
import type { PoiRegistry } from './pois';

// GLB/glTF asset pipeline. This is the drop-in point for higher-fidelity assets
// from any free AI tool (Meshy free tier, Luma Genie, self-hosted TRELLIS /
// Hunyuan3D) or CC0 libraries — they all export glTF that loads here.
// Demonstrated with free CC0 Poly Haven assets: PBR brass lanterns (lit) and a
// photoscanned boulder placed as scenic hero rocks. An optional envMap is set on
// the prop materials ONLY (not the whole scene), so they reflect realistically
// without flattening the stylized world.

const loader = new GLTFLoader();

function applyEnvMap(root: Object3D, envMap: Texture | null) {
  if (!envMap) return;
  root.traverse((o) => {
    const m = (o as Mesh).material;
    if (m && (m as MeshStandardMaterial).isMeshStandardMaterial) {
      (m as MeshStandardMaterial).envMap = envMap;
      (m as MeshStandardMaterial).envMapIntensity = 0.7;
    }
  });
}

// Drop a model on the ground at (x,z), normalised to a TARGET height in world
// units (photoscans ship at unpredictable native scale — measure, then fit), and
// seat its bounding box so the base rests on the terrain. Robust to any pivot.
const _v = new Vector3();
function place(parent: Group, model: Object3D, x: number, z: number, targetH: number, rotY: number) {
  const inst = model.clone(true);
  inst.rotation.y = rotY;
  inst.updateWorldMatrix(true, true);
  const nativeH = new Box3().setFromObject(inst).getSize(_v).y || 1;
  inst.scale.setScalar(targetH / nativeH);
  inst.updateWorldMatrix(true, true);
  const box = new Box3().setFromObject(inst);
  inst.position.set(x, height(x, z) - box.min.y, z);
  parent.add(inst);
  return { height: targetH };
}

export async function loadProps(
  scene: import('three').Scene,
  envMap: Texture | null = null,
  reg: PoiRegistry | null = null,
): Promise<void> {
  const group = new Group();
  const spawn = getSpawn();

  // --- Hero boulders (photoscanned PBR) — a handful, not mass scatter ---
  const rock = (await loader.loadAsync('/models/coast_rocks_01/coast_rocks_01_1k.gltf')).scene;
  applyEnvMap(rock, envMap);
  const rockSpots: Array<[number, number, number, number]> = [
    [spawn.x + 16, spawn.z - 10, 3.0, 0.4],
    [spawn.x - 20, spawn.z - 4, 4.2, 2.1],
    [spawn.x + 6, spawn.z - 40, 3.4, 1.2],
    [spawn.x - 34, spawn.z - 30, 5.0, 3.3],
    [spawn.x + 30, spawn.z - 26, 2.6, 0.8],
  ];
  for (const [x, z, s, r] of rockSpots) place(group, rock, x, z, s, r);

  // --- Brass lanterns (PBR, lit) flanking the pagoda + by the spawn ---
  const lantern = (await loader.loadAsync('/models/Lantern_01/Lantern_01_1k.gltf')).scene;
  applyEnvMap(lantern, envMap);
  const lanternSpots: Array<[number, number, number]> = [
    [4, -54, 0],
    [16, -54, 0],
    [spawn.x + 3, spawn.z - 6, 0.6],
  ];
  for (const [x, z, r] of lanternSpots) {
    const { height: h } = place(group, lantern, x, z, 1.6, r);
    const gy = height(x, z);
    const lamp = new PointLight(0xffb86b, 6, 16, 2);
    lamp.position.set(x, gy + h * 0.7, z);
    group.add(lamp);
    reg?.add('Tōrō  灯籠', 'old brass lantern', new Vector3(x, gy + h * 0.5, z), 40);
  }

  scene.add(group);
}
