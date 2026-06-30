import {
  BufferGeometry,
  PlaneGeometry,
  Mesh,
  MeshStandardMaterial,
  Float32BufferAttribute,
  Color,
  Group,
} from 'three';
import { height, colorAt } from './heightField';

// ChunkManager builds a fixed N×N grid of flat-shaded terrain tiles from the
// height field. v1 renders the whole grid once (large-finite, fog-hidden edges).
// The chunk seam is the natural place to add streaming load/unload later — the
// per-chunk build below already takes a chunk (cx,cz) coordinate.

export const CHUNK_SIZE = 64;
export const CHUNK_SEGMENTS = 32;
export const GRID_RADIUS = 3; // (2R+1)^2 chunks => 7x7

const _color = new Color();

function buildChunk(cx: number, cz: number): Mesh {
  const geo = new PlaneGeometry(CHUNK_SIZE, CHUNK_SIZE, CHUNK_SEGMENTS, CHUNK_SEGMENTS);
  geo.rotateX(-Math.PI / 2);
  const flat = geo.toNonIndexed() as BufferGeometry;
  geo.dispose();

  const pos = flat.getAttribute('position') as Float32BufferAttribute;
  const colors = new Float32Array(pos.count * 3);
  const originX = cx * CHUNK_SIZE;
  const originZ = cz * CHUNK_SIZE;

  for (let i = 0; i < pos.count; i++) {
    const wx = pos.getX(i) + originX;
    const wz = pos.getZ(i) + originZ;
    const y = height(wx, wz);
    pos.setY(i, y);
    colorAt(wx, wz, y, _color);
    colors[i * 3] = _color.r;
    colors[i * 3 + 1] = _color.g;
    colors[i * 3 + 2] = _color.b;
  }
  pos.needsUpdate = true;
  flat.setAttribute('color', new Float32BufferAttribute(colors, 3));
  flat.computeVertexNormals();

  const mat = new MeshStandardMaterial({
    vertexColors: true,
    flatShading: true,
    roughness: 1,
    metalness: 0,
  });

  const mesh = new Mesh(flat, mat);
  mesh.position.set(originX, 0, originZ);
  return mesh;
}

export class ChunkManager {
  readonly group = new Group();

  constructor() {
    for (let cz = -GRID_RADIUS; cz <= GRID_RADIUS; cz++) {
      for (let cx = -GRID_RADIUS; cx <= GRID_RADIUS; cx++) {
        this.group.add(buildChunk(cx, cz));
      }
    }
  }

  // Half-extent of the rendered world (used to gently keep the player inside
  // the finite grid until streaming exists).
  get halfExtent(): number {
    return (GRID_RADIUS + 0.5) * CHUNK_SIZE;
  }
}
