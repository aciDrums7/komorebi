import {
  Mesh,
  PlaneGeometry,
  MeshStandardMaterial,
  Float32BufferAttribute,
} from 'three';
import { WATER_LEVEL } from './heightField';
import { GRID_RADIUS, CHUNK_SIZE } from './terrain';

// A single translucent plane at sea level with a gentle vertex ripple. Cheap,
// reads as still lake water under the warm light. Sits across the whole grid;
// terrain pokes through it to form shores, lakes and river channels.
export class Water {
  readonly mesh: Mesh;
  private base: Float32Array;
  private geo: PlaneGeometry;

  constructor() {
    const span = (GRID_RADIUS * 2 + 2) * CHUNK_SIZE;
    this.geo = new PlaneGeometry(span, span, 40, 40);
    this.geo.rotateX(-Math.PI / 2);
    const pos = this.geo.getAttribute('position') as Float32BufferAttribute;
    this.base = new Float32Array(pos.count * 2);
    for (let i = 0; i < pos.count; i++) {
      this.base[i * 2] = pos.getX(i);
      this.base[i * 2 + 1] = pos.getZ(i);
    }
    const mat = new MeshStandardMaterial({
      color: 0x2a7d8f,
      transparent: true,
      opacity: 0.72,
      roughness: 0.25,
      metalness: 0.1,
    });
    this.mesh = new Mesh(this.geo, mat);
    this.mesh.position.y = WATER_LEVEL;
  }

  update(t: number) {
    const pos = this.geo.getAttribute('position') as Float32BufferAttribute;
    for (let i = 0; i < pos.count; i++) {
      const x = this.base[i * 2];
      const z = this.base[i * 2 + 1];
      const y = Math.sin(x * 0.05 + t * 0.8) * 0.18 + Math.cos(z * 0.06 + t * 0.6) * 0.16;
      pos.setY(i, y);
    }
    pos.needsUpdate = true;
  }
}
