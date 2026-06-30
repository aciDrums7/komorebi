// Ambient OST — strictly ONE track at a time. The four supplied pieces play in
// sequence and loop the set forever, so the score keeps evolving without ever
// overlapping. Browsers block autoplay, so playback starts on the first user
// gesture (the click that grabs pointer lock). Missing files = silent no-op.

const PLAYLIST = [
  '/audio/atmos.mp3',
  '/audio/mc1.mp3',
  '/audio/oleole.mp3',
  '/audio/taratata.mp3',
];

export class Ambient {
  private el: HTMLAudioElement;
  private idx = 0;
  private started = false;

  constructor(volume = 0.6) {
    this.el = new Audio();
    this.el.volume = volume;
    this.el.preload = 'auto';
    // When a track finishes, advance to the next and wrap — one at a time.
    this.el.addEventListener('ended', () => {
      this.idx = (this.idx + 1) % PLAYLIST.length;
      this.play();
    });
  }

  private play() {
    this.el.src = PLAYLIST[this.idx];
    this.el.play().catch(() => {});
  }

  start() {
    if (this.started) return;
    this.started = true;
    this.play();
  }

  setVolume(v: number) {
    this.el.volume = Math.max(0, Math.min(1, v));
  }
}
