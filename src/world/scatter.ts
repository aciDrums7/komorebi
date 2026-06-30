import {
  Group,
  InstancedMesh,
  CylinderGeometry,
  ConeGeometry,
  IcosahedronGeometry,
  MeshStandardMaterial,
  Object3D,
  Color,
} from 'three';
import { height, slope, hash2, WATER_LEVEL, getSpawn, SPAWN_CLEARING_RADIUS } from './heightField';
import { GRID_RADIUS, CHUNK_SIZE } from './terrain';

// Deterministic low-poly scatter: pine-like trees on the emerald belt, rocks on
// the steeper slate. Placement is seeded (hash2) so the world is stable between
// runs. Everything is instanced — thousands of props, a handful of draw calls.

interface Placement {
  x: number;
  z: number;
  y: number;
  s: number;
  rot: number;
}

const _dummy = new Object3D();
const _col = new Color();
const CANOPY_LOW = new Color('#2f8f5e');
const CANOPY_HIGH = new Color('#176b46');

function gather(): { trees: Placement[]; rocks: Placement[] } {
  const trees: Placement[] = [];
  const rocks: Placement[] = [];
  const extent = (GRID_RADIUS + 0.5) * CHUNK_SIZE;
  const step = 5.5;
  const spawn = getSpawn();
  const clearSq = SPAWN_CLEARING_RADIUS * SPAWN_CLEARING_RADIUS;
  for (let gz = -extent; gz <= extent; gz += step) {
    for (let gx = -extent; gx <= extent; gx += step) {
      const ix = Math.round(gx / step);
      const iz = Math.round(gz / step);
      const h = hash2(ix, iz);
      const jx = gx + (hash2(ix + 91, iz) - 0.5) * step;
      const jz = gz + (hash2(ix, iz + 53) - 0.5) * step;
      // Keep the spawn clearing open — never spawn the player inside a trunk.
      const sdx = jx - spawn.x;
      const sdz = jz - spawn.z;
      if (sdx * sdx + sdz * sdz < clearSq) continue;
      const y = height(jx, jz);
      const sl = slope(jx, jz);

      // Trees: emerald belt, gentle ground.
      if (y > WATER_LEVEL + 2.5 && y < 30 && sl < 0.42 && h > 0.55) {
        trees.push({ x: jx, z: jz, y, s: 0.8 + hash2(ix + 7, iz + 7) * 1.1, rot: h * Math.PI * 2 });
      }
      // Rocks: higher / steeper, sparse.
      else if (y > 6 && (sl > 0.5 || y > 34) && h < 0.16) {
        rocks.push({ x: jx, z: jz, y, s: 0.6 + hash2(ix + 3, iz + 9) * 1.6, rot: h * 9.0 });
      }
    }
  }
  return { trees, rocks };
}

export function createScatter(): Group {
  const group = new Group();
  const { trees, rocks } = gather();

  // --- Trees: trunk + canopy share transforms across two instanced meshes ---
  const trunkGeo = new CylinderGeometry(0.16, 0.3, 2.4, 5);
  trunkGeo.translate(0, 1.2, 0);
  const canopyGeo = new ConeGeometry(1.7, 4.6, 6);
  canopyGeo.translate(0, 4.0, 0);

  const trunkMat = new MeshStandardMaterial({ color: 0x5a4632, flatShading: true, roughness: 1 });
  // Per-instance tint comes from instanceColor (set below); no vertexColors — a
  // vertexColors material over geometry without a colour attribute renders black.
  const canopyMat = new MeshStandardMaterial({ flatShading: true, roughness: 1 });

  const trunks = new InstancedMesh(trunkGeo, trunkMat, trees.length);
  const canopies = new InstancedMesh(canopyGeo, canopyMat, trees.length);

  trees.forEach((t, i) => {
    _dummy.position.set(t.x, t.y, t.z);
    _dummy.rotation.set(0, t.rot, 0);
    _dummy.scale.setScalar(t.s);
    _dummy.updateMatrix();
    trunks.setMatrixAt(i, _dummy.matrix);
    canopies.setMatrixAt(i, _dummy.matrix);
    _col.copy(CANOPY_LOW).lerp(CANOPY_HIGH, hash2(i * 13 + 1, i * 7 + 3));
    canopies.setColorAt(i, _col);
  });
  trunks.instanceMatrix.needsUpdate = true;
  canopies.instanceMatrix.needsUpdate = true;
  if (canopies.instanceColor) canopies.instanceColor.needsUpdate = true;
  group.add(trunks, canopies);

  // --- Rocks ---
  if (rocks.length) {
    const rockGeo = new IcosahedronGeometry(1, 0);
    const rockMat = new MeshStandardMaterial({ color: 0x6a6f63, flatShading: true, roughness: 1 });
    const rockMesh = new InstancedMesh(rockGeo, rockMat, rocks.length);
    rocks.forEach((r, i) => {
      _dummy.position.set(r.x, r.y + 0.2, r.z);
      _dummy.rotation.set(r.rot, r.rot * 1.7, r.rot * 0.5);
      _dummy.scale.set(r.s, r.s * 0.7, r.s);
      _dummy.updateMatrix();
      rockMesh.setMatrixAt(i, _dummy.matrix);
    });
    rockMesh.instanceMatrix.needsUpdate = true;
    group.add(rockMesh);
  }

  return group;
}
