import { Clock } from 'three';
import { createStage } from './core/scene';
import { Ambient } from './core/audio';
import { Hud } from './core/hud';
import { ChunkManager } from './world/terrain';
import { Water } from './world/water';
import { createScatter } from './world/scatter';
import { Landmarks } from './world/landmarks';
import { PlayerController } from './player/controller';

const mount = document.getElementById('app')!;
const { scene, camera, renderer } = createStage(mount);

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
// Face the nearest landmark at spawn so the discovery hook reads immediately.
const firstLandmark = landmarks.nearest(player.position.x, player.position.z);
if (firstLandmark) player.lookAtXZ(firstLandmark.x, firstLandmark.z);
const ambient = new Ambient();
const hud = new Hud();

// First click both grabs pointer lock (in the controller) and wakes the world.
renderer.domElement.addEventListener('click', () => {
  ambient.start();
  hud.onStart();
});

const clock = new Clock();
function frame() {
  requestAnimationFrame(frame);
  const dt = Math.min(clock.getDelta(), 0.05); // clamp to avoid tunnelling on tab-switch
  const t = clock.elapsedTime;
  player.update(dt);
  water.update(t);
  landmarks.update(player.position, t);
  renderer.render(scene, camera);
}
frame();
