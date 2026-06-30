import { Vector3, PerspectiveCamera, MathUtils } from 'three';

// Points of interest — the uncommon, named things (a sacred peak, a pagoda, a
// torii, an old lantern). Generic terrain/trees/rocks have no POI, so only the
// notable shows a name. The registry answers "what is the player looking at?"
// each frame by the angle between the camera's forward axis and each POI.

export interface Poi {
  name: string; // primary label (e.g. "Fuji-san 富士山")
  sub: string; // subtitle (e.g. "the sacred peak")
  pos: Vector3;
  maxDist: number; // only nameable within this distance
}

const FOCUS_CONE = 0.2; // radians (~11°) — how close to screen-centre to count

const _cp = new Vector3();
const _fwd = new Vector3();
const _to = new Vector3();

export class PoiRegistry {
  private pois: Poi[] = [];

  add(name: string, sub: string, pos: Vector3, maxDist: number) {
    this.pois.push({ name, sub, pos: pos.clone(), maxDist });
  }

  // The POI nearest the centre of view (within the focus cone + its range), or
  // null when the player isn't looking at anything notable.
  focused(camera: PerspectiveCamera): Poi | null {
    camera.getWorldPosition(_cp);
    camera.getWorldDirection(_fwd);
    let best: Poi | null = null;
    let bestAngle = FOCUS_CONE;
    for (const p of this.pois) {
      _to.subVectors(p.pos, _cp);
      if (_to.length() > p.maxDist) continue;
      _to.normalize();
      const ang = Math.acos(MathUtils.clamp(_fwd.dot(_to), -1, 1));
      if (ang < bestAngle) {
        bestAngle = ang;
        best = p;
      }
    }
    return best;
  }
}
