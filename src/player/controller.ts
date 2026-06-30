import { Object3D, Vector3, PerspectiveCamera, Scene, MathUtils } from 'three';
import { height, slope, WATER_LEVEL } from '../world/heightField';

// First-person walker on a camera rig. The rig is a yaw → pitch → camera chain
// with the camera at boom distance 0 (first person). Setting boomDistance > 0
// pulls the camera back along the look axis — the future BG3-style third-person
// zoom — without changing any movement code.

const EYE = 1.7;
const WALK = 7.5;
const SPRINT = 13.5;
const GRAVITY = -24;
const JUMP = 8.5;

export class PlayerController {
  readonly position = new Vector3(0, 0, 0);
  private yaw = 0;
  private pitch = 0;
  private velY = 0;
  private onGround = false;
  private boomDistance = 0;

  private yawObject = new Object3D();
  private pitchObject = new Object3D();
  private keys: Record<string, boolean> = {};
  private locked = false;

  constructor(
    private scene: Scene,
    private camera: PerspectiveCamera,
    private dom: HTMLElement,
    private halfExtent: number,
  ) {
    // Spawn on a gentle, scenic vantage (dry land, easy slope, open view) rather
    // than wherever the origin happens to fall.
    const spot = findSpawn();
    this.position.set(spot.x, height(spot.x, spot.z) + EYE, spot.z);
    this.yaw = Math.PI * 0.15;

    this.scene.add(this.yawObject);
    this.yawObject.add(this.pitchObject);
    this.pitchObject.add(this.camera);
    this.camera.position.set(0, 0, this.boomDistance);

    this.bindInput();
  }

  private bindInput() {
    this.dom.addEventListener('click', () => {
      if (!this.locked) this.dom.requestPointerLock();
    });
    document.addEventListener('pointerlockchange', () => {
      this.locked = document.pointerLockElement === this.dom;
    });
    document.addEventListener('mousemove', (e) => {
      if (!this.locked) return;
      const sens = 0.0022;
      this.yaw -= e.movementX * sens;
      this.pitch -= e.movementY * sens;
      this.pitch = MathUtils.clamp(this.pitch, -Math.PI / 2 + 0.05, Math.PI / 2 - 0.05);
    });
    const set = (e: KeyboardEvent, v: boolean) => {
      this.keys[e.code] = v;
    };
    window.addEventListener('keydown', (e) => set(e, true));
    window.addEventListener('keyup', (e) => set(e, false));
  }

  get isLocked() {
    return this.locked;
  }

  setBoomDistance(d: number) {
    this.boomDistance = Math.max(0, d);
    this.camera.position.set(0, 0, this.boomDistance);
  }

  // Face a world point (used at spawn to look toward the nearest landmark).
  lookAtXZ(x: number, z: number) {
    this.yaw = Math.atan2(x - this.position.x, z - this.position.z) + Math.PI;
  }

  update(dt: number) {
    // Horizontal movement relative to yaw only (look up/down doesn't tilt walk).
    const forward = (this.keys['KeyW'] ? 1 : 0) - (this.keys['KeyS'] ? 1 : 0);
    const strafe = (this.keys['KeyD'] ? 1 : 0) - (this.keys['KeyA'] ? 1 : 0);
    const speed = this.keys['ShiftLeft'] || this.keys['ShiftRight'] ? SPRINT : WALK;

    const sinY = Math.sin(this.yaw);
    const cosY = Math.cos(this.yaw);
    // forward = -z in look space.
    let dx = (-sinY * forward + cosY * strafe);
    let dz = (-cosY * forward - sinY * strafe);
    const len = Math.hypot(dx, dz);
    if (len > 0) {
      dx = (dx / len) * speed * dt;
      dz = (dz / len) * speed * dt;
      this.position.x += dx;
      this.position.z += dz;
    }

    // Keep inside the finite world for now (soft clamp just shy of the fog wall).
    const lim = this.halfExtent - 6;
    this.position.x = MathUtils.clamp(this.position.x, -lim, lim);
    this.position.z = MathUtils.clamp(this.position.z, -lim, lim);

    // Gravity + terrain follow.
    const ground = height(this.position.x, this.position.z) + EYE;
    this.velY += GRAVITY * dt;
    this.position.y += this.velY * dt;
    if (this.position.y <= ground) {
      this.position.y = ground;
      this.velY = 0;
      this.onGround = true;
    } else {
      this.onGround = false;
    }
    if (this.onGround && this.keys['Space']) {
      this.velY = JUMP;
      this.onGround = false;
    }

    // Drive the rig.
    this.yawObject.position.copy(this.position);
    this.yawObject.rotation.y = this.yaw;
    this.pitchObject.rotation.x = this.pitch;
  }
}

// Pick a pleasant starting spot: dry land above the shoreline, gentle slope (no
// spawning inside a cliff face), as open as we can find within a small radius of
// origin. Deterministic — scans a fixed spiral, keeps the best-scoring cell.
function findSpawn(): { x: number; z: number } {
  let best = { x: 0, z: 0 };
  let bestScore = -Infinity;
  for (let r = 8; r <= 140; r += 8) {
    for (let a = 0; a < Math.PI * 2; a += Math.PI / 8) {
      const x = Math.cos(a) * r;
      const z = Math.sin(a) * r;
      const y = height(x, z);
      if (y < WATER_LEVEL + 2.5 || y > 22) continue; // dry, below treeline
      const s = slope(x, z);
      // Prefer flat, mid-elevation ground; mild bonus for a bit of height (view).
      const score = -s * 4 - Math.abs(y - 8) * 0.15;
      if (score > bestScore) {
        bestScore = score;
        best = { x, z };
      }
    }
  }
  return best;
}
