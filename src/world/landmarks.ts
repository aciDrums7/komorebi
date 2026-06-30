import {
  Group,
  Mesh,
  CylinderGeometry,
  BoxGeometry,
  MeshBasicMaterial,
  MeshStandardMaterial,
  AdditiveBlending,
  Vector3,
} from 'three';
import { height, hash2 } from './heightField';
import { GRID_RADIUS, CHUNK_SIZE } from './terrain';

// Landmarks — the discovery hook. Golden light beams on prominent peaks, each
// marked by a vermilion torii. Visible from across the world through the fog;
// they pull the player forward. The proximity-intensity logic is the seam where
// collectibles / zen-mode reveals plug in later.

interface Beam {
  mat: MeshBasicMaterial;
  pos: Vector3;
}

export class Landmarks {
  readonly group = new Group();
  private beams: Beam[] = [];

  constructor() {
    const extent = (GRID_RADIUS + 0.5) * CHUNK_SIZE;
    const cell = 64;
    for (let gz = -extent; gz <= extent; gz += cell) {
      for (let gx = -extent; gx <= extent; gx += cell) {
        const ix = Math.round(gx / cell);
        const iz = Math.round(gz / cell);
        const h = hash2(ix * 17, iz * 31);
        // Jittered site, only on genuine highlands, sparse.
        const x = gx + (hash2(ix + 5, iz) - 0.5) * cell * 0.6;
        const z = gz + (hash2(ix, iz + 5) - 0.5) * cell * 0.6;
        const y = height(x, z);
        if (y > 34 && h > 0.72) this.placeSite(x, y, z);
      }
    }
    // Guarantee at least one beam near spawn so the hook always reads.
    if (this.beams.length === 0) {
      const x = 120, z = -90;
      this.placeSite(x, height(x, z), z);
    }
  }

  private placeSite(x: number, y: number, z: number) {
    // Golden beam.
    const beamGeo = new CylinderGeometry(0.7, 0.7, 140, 8, 1, true);
    const beamMat = new MeshBasicMaterial({
      color: 0xf2c863,
      transparent: true,
      opacity: 0.22,
      blending: AdditiveBlending,
      depthWrite: false,
    });
    const beam = new Mesh(beamGeo, beamMat);
    beam.position.set(x, y + 70, z);
    this.group.add(beam);
    this.beams.push({ mat: beamMat, pos: new Vector3(x, y, z) });

    // Vermilion torii at the base.
    this.group.add(this.buildTorii(x, y, z, hash2(Math.round(x), Math.round(z)) * Math.PI));
  }

  private buildTorii(x: number, y: number, z: number, rot: number): Group {
    const torii = new Group();
    const mat = new MeshStandardMaterial({ color: 0xc0392b, flatShading: true, roughness: 0.9 });
    const pillar = new BoxGeometry(0.45, 6, 0.45);
    const left = new Mesh(pillar, mat); left.position.set(-2.3, 3, 0);
    const right = new Mesh(pillar, mat); right.position.set(2.3, 3, 0);
    const kasagi = new Mesh(new BoxGeometry(6.4, 0.6, 0.8), mat); kasagi.position.set(0, 6.2, 0);
    const nuki = new Mesh(new BoxGeometry(5.4, 0.4, 0.55), mat); nuki.position.set(0, 4.7, 0);
    torii.add(left, right, kasagi, nuki);
    torii.position.set(x, y, z);
    torii.rotation.y = rot;
    return torii;
  }

  // Nearest landmark to a point (used to orient the player at spawn).
  nearest(x: number, z: number): Vector3 | null {
    let best: Vector3 | null = null;
    let bestD = Infinity;
    for (const b of this.beams) {
      const dx = b.pos.x - x;
      const dz = b.pos.z - z;
      const d = dx * dx + dz * dz;
      if (d < bestD) {
        bestD = d;
        best = b.pos;
      }
    }
    return best;
  }

  update(playerPos: Vector3, t: number) {
    for (const b of this.beams) {
      const d = playerPos.distanceTo(b.pos);
      // Brighten as the player nears; everyone gets a slow shared shimmer.
      const near = Math.max(0, 1 - d / 90);
      b.mat.opacity = 0.18 + near * 0.4 + Math.sin(t * 1.5) * 0.04;
    }
  }
}
