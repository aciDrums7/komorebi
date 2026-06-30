import { Clock } from 'three';
import { createStage } from './core/scene';
import { createSky, createSun } from './core/sky';
import { loadEnvMap } from './core/env';
import { createComposer } from './core/postprocess';
import { Ambient } from './core/audio';
import { Hud } from './core/hud';
import { ChunkManager } from './world/terrain';
import { Water } from './world/water';
import { createScatter } from './world/scatter';
import { Landmarks } from './world/landmarks';
import { loadProps } from './world/props';
import { PoiRegistry } from './world/pois';
import { PlayerController } from './player/controller';

const mount = document.getElementById('app')!;
const { scene, camera, renderer } = createStage(mount);

// Stylized gradient sky dome + glowing sun disc (the background).
scene.add(createSky());
scene.add(createSun());

// World — all sampled from the shared height field, so nothing desyncs.
const chunks = new ChunkManager();
scene.add(chunks.group);

const water = new Water();
scene.add(water.mesh);

scene.add(createScatter());

const landmarks = new Landmarks();
scene.add(landmarks.group);

// Discovery: named points of interest, surfaced when the player looks at them.
const pois = new PoiRegistry();
landmarks.registerPois(pois);

// Higher-fidelity GLB props (CC0 lanterns + photoscanned rocks). The HDRI envMap
// is applied to the props only — they reflect realistically, the world keeps its
// stylized palette. Lanterns register themselves as POIs.
loadEnvMap(renderer)
  .then((envMap) => loadProps(scene, envMap, pois))
  .catch((e) => {
    console.error('props/env load failed', e);
    return loadProps(scene, null, pois);
  });

// Player + presentation.
const player = new PlayerController(scene, camera, renderer.domElement, chunks.halfExtent);
// Face Mount Fuji at spawn — the grand vista, with the pagoda framed in front.
player.lookAtXZ(landmarks.hero.x, landmarks.hero.z);
const ambient = new Ambient();
const hud = new Hud();

// First click both grabs pointer lock (in the controller) and wakes the world.
renderer.domElement.addEventListener('click', () => {
  ambient.start();
  hud.onStart();
});

// Postprocessing (bloom / SMAA / vignette / warm grade / ACES). Owns tone mapping.
const composer = createComposer(renderer, scene, camera);
window.addEventListener('resize', () => {
  composer.setSize(window.innerWidth, window.innerHeight);
});

const clock = new Clock();
function frame() {
  requestAnimationFrame(frame);
  const dt = Math.min(clock.getDelta(), 0.05); // clamp to avoid tunnelling on tab-switch
  const t = clock.elapsedTime;
  player.update(dt);
  water.update(t);
  landmarks.update(player.position, t);
  const poi = pois.focused(camera);
  hud.setPoi(poi ? poi.name : null, poi ? poi.sub : '');
  hud.setCombo(player.combo);
  composer.render(dt);
}
frame();
