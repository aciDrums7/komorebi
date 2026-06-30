import { Clock } from 'three';
import { createStage } from './core/scene';
import { createSky, createSun } from './core/sky';
import { createComposer } from './core/postprocess';
import { Ambient } from './core/audio';
import { Hud } from './core/hud';
import { ChunkManager } from './world/terrain';
import { Water } from './world/water';
import { createScatter } from './world/scatter';
import { Landmarks } from './world/landmarks';
import { PlayerController } from './player/controller';

const mount = document.getElementById('app')!;
const { scene, camera, renderer } = createStage(mount);

// Sky dome + bright sun disc (the sun glows once bloom catches it).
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
  composer.render(dt);
}
frame();
