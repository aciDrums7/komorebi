import { Object3D, Vector3, PerspectiveCamera, Scene, MathUtils } from 'three';
import { height, getSpawn } from '../world/heightField';

// First-person walker on a camera rig. The rig is a yaw → pitch → camera chain
// with the camera at boom distance 0 (first person). Setting boomDistance > 0
// pulls the camera back along the look axis — the future BG3-style third-person
// zoom — without changing any movement code.

const EYE = 1.7;
const WALK = 7.5;
const SPRINT = 13.5;
const GRAVITY = -24;
const JUMP = 8.5;

// Chained-jump momentum: time a jump to the instant of landing and the combo
// climbs, amplifying both height and horizontal slingshot — a long enough chain
// can leap clear across the island.
const GROUND_ACCEL = 13; // how fast ground velocity snaps to input
const AIR_ACCEL = 9; // mid-air steering (units/s²)
const AIR_DRAG = 0.18; // gentle air drag (per second)
const COMBO_WINDOW = 0.22; // s after landing in which a jump chains
const JUMP_BUFFER = 0.12; // s a jump press is remembered before landing
const COMBO_VBOOST = 0.16; // +height per combo step
const COMBO_HBOOST = 0.22; // ×horizontal speed per combo step
const COMBO_FWD_ADD = 2.4; // forward impulse per combo step
const MAX_COMBO = 8;
const MAX_HSPEED = 62; // horizontal speed cap (units/s)

export class PlayerController {
  readonly position = new Vector3(0, 0, 0);
  private yaw = 0;
  private pitch = 0;
  private velY = 0;
  private hVel = new Vector3(); // horizontal velocity (x,z), z in .z
  private onGround = false;
  private boomDistance = 0;

  // Jump-chain state.
  private spaceWas = false;
  private jumpBuffer = 0;
  private landTimer = 0;
  private jumpCombo = 0;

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
    // Spawn in the shared open clearing (dry, gentle, north-of-Fuji vista).
    const spot = getSpawn();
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

  get combo() {
    return this.jumpCombo;
  }

  update(dt: number) {
    // Input direction in world space (relative to yaw; pitch doesn't tilt walk).
    const forward = (this.keys['KeyW'] ? 1 : 0) - (this.keys['KeyS'] ? 1 : 0);
    const strafe = (this.keys['KeyD'] ? 1 : 0) - (this.keys['KeyA'] ? 1 : 0);
    const sinY = Math.sin(this.yaw);
    const cosY = Math.cos(this.yaw);
    let ix = -sinY * forward + cosY * strafe; // forward = -z in look space
    let iz = -cosY * forward - sinY * strafe;
    const ilen = Math.hypot(ix, iz);
    if (ilen > 0) {
      ix /= ilen;
      iz /= ilen;
    }
    const speed = this.keys['ShiftLeft'] || this.keys['ShiftRight'] ? SPRINT : WALK;

    // Jump input: edge-detect + small buffer so a press just before landing still
    // chains.
    const jumpPressed = !!this.keys['Space'] && !this.spaceWas;
    this.spaceWas = !!this.keys['Space'];
    if (jumpPressed) this.jumpBuffer = JUMP_BUFFER;
    if (this.jumpBuffer > 0) this.jumpBuffer -= dt;

    // Horizontal velocity: snappy on the ground, momentum-preserving in the air.
    if (this.onGround) {
      const k = 1 - Math.exp(-GROUND_ACCEL * dt);
      this.hVel.x += (ix * speed - this.hVel.x) * k;
      this.hVel.z += (iz * speed - this.hVel.z) * k;
    } else {
      this.hVel.x += ix * AIR_ACCEL * dt;
      this.hVel.z += iz * AIR_ACCEL * dt;
      const drag = Math.max(0, 1 - AIR_DRAG * dt);
      this.hVel.x *= drag;
      this.hVel.z *= drag;
    }
    const hs = Math.hypot(this.hVel.x, this.hVel.z);
    if (hs > MAX_HSPEED) {
      const s = MAX_HSPEED / hs;
      this.hVel.x *= s;
      this.hVel.z *= s;
    }

    this.position.x += this.hVel.x * dt;
    this.position.z += this.hVel.z * dt;

    // Keep inside the finite world (soft clamp just shy of the fog wall); kill the
    // momentum that drove us into the wall.
    const lim = this.halfExtent - 6;
    if (this.position.x < -lim || this.position.x > lim) {
      this.position.x = MathUtils.clamp(this.position.x, -lim, lim);
      this.hVel.x = 0;
    }
    if (this.position.z < -lim || this.position.z > lim) {
      this.position.z = MathUtils.clamp(this.position.z, -lim, lim);
      this.hVel.z = 0;
    }

    // Gravity + terrain follow, with landing detection that opens the chain window.
    const ground = height(this.position.x, this.position.z) + EYE;
    this.velY += GRAVITY * dt;
    this.position.y += this.velY * dt;
    const wasAirborne = !this.onGround;
    if (this.position.y <= ground) {
      this.position.y = ground;
      if (this.velY < 0) this.velY = 0;
      if (wasAirborne) {
        this.onGround = true;
        this.landTimer = COMBO_WINDOW; // jump now to chain
      }
    } else {
      this.onGround = false;
    }
    if (this.landTimer > 0) this.landTimer -= dt;

    // Execute a (possibly chained) jump.
    if (this.onGround && this.jumpBuffer > 0) {
      const chained = this.landTimer > 0; // landed within the window
      this.jumpCombo = chained ? Math.min(this.jumpCombo + 1, MAX_COMBO) : 0;
      this.velY = JUMP * (1 + this.jumpCombo * COMBO_VBOOST);
      // Horizontal slingshot: amplify current momentum + a forward impulse, so the
      // chain builds toward island-spanning leaps.
      const boost = 1 + this.jumpCombo * COMBO_HBOOST;
      this.hVel.x = this.hVel.x * boost - sinY * this.jumpCombo * COMBO_FWD_ADD;
      this.hVel.z = this.hVel.z * boost - cosY * this.jumpCombo * COMBO_FWD_ADD;
      this.onGround = false;
      this.landTimer = 0;
      this.jumpBuffer = 0;
    }

    // Drive the rig.
    this.yawObject.position.copy(this.position);
    this.yawObject.rotation.y = this.yaw;
    this.pitchObject.rotation.x = this.pitch;
  }
}
