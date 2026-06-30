import {
  Group,
  Mesh,
  BoxGeometry,
  ConeGeometry,
  MeshStandardMaterial,
} from 'three';

// Low-poly 5-tier Japanese pagoda (Chureito style).
// Each tier tapers by 0.82×; the square-pyramid roof overhangs ~1.4× the body.
// Total height ≈ 15 units; base footprint ≈ 6 units wide.

const TIERS = 5;
const TAPER = 0.82;                 // width multiplier per ascending tier
const BODY_H = 1.6;                 // dark-wood box body height per tier
const ROOF_H = 1.0;                 // square-pyramid roof height per tier
const TIER_STEP = BODY_H + ROOF_H;  // 2.6 — next tier base sits at previous roof apex

export function createPagoda(x: number, y: number, z: number, rot: number): Group {
  const pagoda = new Group();

  const roofMat  = new MeshStandardMaterial({ color: 0xc0392b, flatShading: true, roughness: 0.85 });
  const bodyMat  = new MeshStandardMaterial({ color: 0x3a2a1f, flatShading: true, roughness: 1.0  });
  const finialMat = new MeshStandardMaterial({ color: 0xe9c46a, flatShading: true, roughness: 0.5  });

  // Sinbashira: continuous central post hidden inside all tier bodies — structural
  // continuity that mirrors the real timber column running through historical pagodas.
  const postH = TIERS * TIER_STEP; // 13 units; top coincides with last roof apex
  const post = new Mesh(new BoxGeometry(0.3, postH, 0.3), bodyMat);
  post.position.y = postH / 2;
  pagoda.add(post);

  for (let i = 0; i < TIERS; i++) {
    const scale = Math.pow(TAPER, i);
    const bodyW = 6 * scale;
    const baseY = i * TIER_STEP;

    // Body: dark-wood box, floor at this tier's base level, builds upward.
    const body = new Mesh(new BoxGeometry(bodyW, BODY_H, bodyW), bodyMat);
    body.position.y = baseY + BODY_H / 2;
    pagoda.add(body);

    // Roof: 4-segment ConeGeometry = square pyramid, rotated π/4 so its four sloped
    // faces run parallel to the body walls below (edges face N/S/E/W).
    // Circumradius = bodyW → actual axis-aligned footprint = bodyW·√2 ≈ 1.41× body
    // width, giving ~1.2-unit eave overhang on each side at the base tier.
    const roof = new Mesh(new ConeGeometry(bodyW, ROOF_H, 4), roofMat);
    roof.rotation.y = Math.PI / 4;
    roof.position.y = baseY + BODY_H + ROOF_H / 2;
    pagoda.add(roof);
  }

  // Gold finial: small spire capping the sinbashira. Base sits at the 5th-tier
  // roof apex (y = postH = 13), apex at y = 15 → total structure height ≈ 15 units.
  const finial = new Mesh(new ConeGeometry(0.28, 2.0, 4), finialMat);
  finial.rotation.y = Math.PI / 4;
  finial.position.y = postH + 1.0; // center = 14, apex = 15
  pagoda.add(finial);

  pagoda.position.set(x, y, z);
  pagoda.rotation.y = rot;
  return pagoda;
}
