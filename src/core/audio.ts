// Generative-feeling OST. Two layers for the Eno / C418 mood:
//   bed   — atmos.mp3, a continuous ambient loop, low and constant.
//   layer — the melodic tracks, played one after another and looping the set,
//           so the score keeps evolving instead of repeating one loop.
// Browsers block autoplay, so everything starts on the first user gesture (the
// click that grabs pointer lock). Missing files = silent no-op, never an error.

const BED = '/audio/atmos.mp3';
const LAYER = ['/audio/mc1.mp3', '/audio/oleole.mp3', '/audio/taratata.mp3'];

export class Ambient {
  private bed: HTMLAudioElement;
  private layer: HTMLAudioElement;
  private idx = 0;
  private started = false;

  constructor(bedVolume = 0.4, layerVolume = 0.6) {
    this.bed = new Audio(BED);
    this.bed.loop = true;
    this.bed.volume = bedVolume;
    this.bed.preload = 'auto';

    this.layer = new Audio();
    this.layer.volume = layerVolume;
    this.layer.preload = 'auto';
    // Advance through the melodic tracks, wrapping forever.
    this.layer.addEventListener('ended', () => {
      this.idx = (this.idx + 1) % LAYER.length;
      this.layer.src = LAYER[this.idx];
      this.layer.play().catch(() => {});
    });
  }

  start() {
    if (this.started) return;
    this.started = true;
    this.bed.play().catch(() => {
      this.started = false;
    });
    this.layer.src = LAYER[this.idx];
    this.layer.play().catch(() => {});
  }

  setVolume(v: number) {
    const c = Math.max(0, Math.min(1, v));
    this.bed.volume = c * 0.66;
    this.layer.volume = c;
  }
}
