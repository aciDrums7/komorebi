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
import { height, FUJI_CENTER_X, FUJI_CENTER_Z, fujiSummitY } from './heightField';
import { createPagoda } from './pagoda';
import type { PoiRegistry } from './pois';

// Landmarks — the discovery hook. A golden beam crowns Mount Fuji's summit
// (visible from everywhere, the mountain you walk toward); a vermilion pagoda
// stands on the sightline between spawn and the peak for the iconic framed
// vista; a couple of torii mark quieter spots. Beams brighten as the player
// nears — the seam where collectibles / zen-mode reveals plug in later.

interface Beam {
  mat: MeshBasicMaterial;
  pos: Vector3;
}

export class Landmarks {
  readonly group = new Group();
  private beams: Beam[] = [];
  // Named points of interest, surfaced by the look-at discovery system.
  readonly pois: Array<{ name: string; sub: string; pos: Vector3; maxDist: number }> = [];

  constructor() {
    // Hero: Mount Fuji summit beam — tall and bright, the anchor of the world.
    const summit = fujiSummitY();
    this.addBeam(FUJI_CENTER_X, summit, FUJI_CENTER_Z, 200, 0.3);
    // Aim the POI at the mountain's mid-body, not the very tip, so a glance at
    // the slopes still names it.
    this.pois.push({
      name: 'Monte Pelatos',
      sub: 'the sacred peak',
      pos: new Vector3(FUJI_CENTER_X, summit * 0.4, FUJI_CENTER_Z),
      maxDist: 700,
    });

    // Vermilion pagoda framed in front of Fuji (slightly off the dead-centre
    // line so it doesn't fully occlude the peak), with its own softer beam.
    const px = 10, pz = -62;
    const py = height(px, pz);
    this.group.add(createPagoda(px, py, pz, Math.PI));
    this.addBeam(px, py, pz, 110, 0.18);
    this.pois.push({
      name: 'Chūreitō  忠霊塔',
      sub: 'five-story pagoda',
      pos: new Vector3(px, py + 8, pz),
      maxDist: 240,
    });

    // Two torii at quieter spots on land.
    for (const [tx, tz] of [[-78, -18], [86, -64]] as const) {
      const ty = height(tx, tz);
      this.group.add(this.buildTorii(tx, ty, tz, height(tx + 1, tz)));
      this.addBeam(tx, ty, tz, 80, 0.14);
      this.pois.push({
        name: 'Torii  鳥居',
        sub: 'the threshold',
        pos: new Vector3(tx, ty + 4, tz),
        maxDist: 140,
      });
    }
  }

  // Hand the discovery system every named landmark.
  registerPois(reg: PoiRegistry) {
    for (const p of this.pois) reg.add(p.name, p.sub, p.pos, p.maxDist);
  }

  // Fuji summit — the grand vista the player is oriented toward at spawn.
  get hero(): Vector3 {
    return new Vector3(FUJI_CENTER_X, fujiSummitY(), FUJI_CENTER_Z);
  }

  private addBeam(x: number, y: number, z: number, h: number, baseOpacity: number) {
    const geo = new CylinderGeometry(0.7, 0.7, h, 8, 1, true);
    const mat = new MeshBasicMaterial({
      color: 0xf2c863,
      transparent: true,
      opacity: baseOpacity,
      blending: AdditiveBlending,
      depthWrite: false,
    });
    const beam = new Mesh(geo, mat);
    beam.position.set(x, y + h / 2, z);
    beam.renderOrder = 2;
    this.group.add(beam);
    this.beams.push({ mat, pos: new Vector3(x, y, z) });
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

  // Nearest landmark to a point.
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
      const near = Math.max(0, 1 - d / 90);
      b.mat.opacity = 0.14 + near * 0.4 + Math.sin(t * 1.5) * 0.04;
    }
  }
}
