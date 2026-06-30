/**
 * Postprocessing stack — zen golden-hour mood.
 *
 * Caller requirements:
 *   1. Set `renderer.toneMapping = NoToneMapping` BEFORE calling createComposer
 *      (ToneMappingEffect owns tone mapping; double-mapping washes out the image).
 *   2. Replace `renderer.render(scene, camera)` with `composer.render(dt)` in the
 *      animation loop (dt = clock.getDelta()).
 *   3. On resize: call `composer.setSize(width, height)`.
 */

import {
  WebGLRenderer,
  Scene,
  Camera,
  HalfFloatType,
} from 'three';

import {
  EffectComposer,
  RenderPass,
  EffectPass,
  BloomEffect,
  BrightnessContrastEffect,
  HueSaturationEffect,
  VignetteEffect,
  SMAAEffect,
  ToneMappingEffect,
  ToneMappingMode,
} from 'postprocessing';

export function createComposer(
  renderer: WebGLRenderer,
  scene: Scene,
  camera: Camera,
): EffectComposer {
  const composer = new EffectComposer(renderer, { frameBufferType: HalfFloatType });

  // 1. Geometry pass.
  composer.addPass(new RenderPass(scene, camera));

  // 2. Effect pass — order matters: bloom first (adds light), then grade + AA + tone.
  const bloom = new BloomEffect({
    mipmapBlur: true,
    intensity: 0.8,
    luminanceThreshold: 0.6,
    luminanceSmoothing: 0.3,
  });

  // Subtle warm grade.
  const brightnessContrast = new BrightnessContrastEffect({ contrast: 0.08 });
  const hueSaturation = new HueSaturationEffect({ saturation: 0.12 });

  // Soft vignette — keeps eyes centred without looking like Instagram.
  const vignette = new VignetteEffect({ darkness: 0.42, offset: 0.4 });

  // SMAA — the single biggest perceived-quality win; kills jagged edges.
  const smaa = new SMAAEffect();

  // Filmic tone mapping (renderer.toneMapping must be NoToneMapping).
  const toneMapping = new ToneMappingEffect({ mode: ToneMappingMode.ACES_FILMIC });

  composer.addPass(
    new EffectPass(camera, bloom, brightnessContrast, hueSaturation, vignette, smaa, toneMapping),
  );

  return composer;
}
