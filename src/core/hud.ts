// Minimal overlay. A soft vignette, a start prompt, and a one-line control hint
// that fades after you begin. Z toggles zen mode — every UI element vanishes for
// the "offline-phone" stillness the design calls for. Less is more.

export class Hud {
  private root: HTMLDivElement;
  private prompt: HTMLDivElement;
  private hint: HTMLDivElement;
  private label: HTMLDivElement;
  private labelName: HTMLDivElement;
  private labelSub: HTMLDivElement;
  private combo: HTMLDivElement;
  private currentPoi: string | null = null;
  private currentCombo = 0;
  private zen = false;

  constructor() {
    this.root = document.createElement('div');
    Object.assign(this.root.style, {
      position: 'fixed',
      inset: '0',
      pointerEvents: 'none',
      fontFamily: "'Hiragino Sans', 'Yu Gothic', system-ui, sans-serif",
      color: '#f3ead0',
      letterSpacing: '0.04em',
    } as CSSStyleDeclaration);

    // Warm vignette.
    const vignette = document.createElement('div');
    Object.assign(vignette.style, {
      position: 'fixed',
      inset: '0',
      boxShadow: 'inset 0 0 220px 40px rgba(20,28,18,0.55)',
      pointerEvents: 'none',
    } as CSSStyleDeclaration);

    this.prompt = document.createElement('div');
    this.prompt.textContent = '木漏れ日  ·  click to wander';
    Object.assign(this.prompt.style, {
      position: 'fixed',
      top: '50%',
      left: '50%',
      transform: 'translate(-50%,-50%)',
      fontSize: '22px',
      fontWeight: '300',
      textShadow: '0 2px 14px rgba(0,0,0,0.5)',
      transition: 'opacity 0.8s ease',
    } as CSSStyleDeclaration);

    this.hint = document.createElement('div');
    this.hint.textContent =
      'WASD move · mouse look · shift run · space jump (chain on landing!) · Z zen';
    Object.assign(this.hint.style, {
      position: 'fixed',
      bottom: '24px',
      left: '50%',
      transform: 'translateX(-50%)',
      fontSize: '13px',
      opacity: '0.0',
      transition: 'opacity 0.8s ease',
      textShadow: '0 1px 8px rgba(0,0,0,0.6)',
    } as CSSStyleDeclaration);

    // Discovery label — appears when looking at a named point of interest.
    this.label = document.createElement('div');
    Object.assign(this.label.style, {
      position: 'fixed',
      top: '38%',
      left: '50%',
      transform: 'translate(-50%,-50%)',
      textAlign: 'center',
      opacity: '0',
      transition: 'opacity 0.6s ease',
      textShadow: '0 2px 16px rgba(0,0,0,0.6)',
    } as CSSStyleDeclaration);
    this.labelName = document.createElement('div');
    Object.assign(this.labelName.style, {
      fontSize: '26px',
      fontWeight: '300',
      letterSpacing: '0.08em',
    } as CSSStyleDeclaration);
    this.labelSub = document.createElement('div');
    Object.assign(this.labelSub.style, {
      fontSize: '13px',
      marginTop: '6px',
      opacity: '0.75',
      letterSpacing: '0.18em',
      textTransform: 'uppercase',
    } as CSSStyleDeclaration);
    this.label.append(this.labelName, this.labelSub);

    // Jump-chain combo readout — builds as you time landings.
    this.combo = document.createElement('div');
    Object.assign(this.combo.style, {
      position: 'fixed',
      bottom: '64px',
      left: '50%',
      transform: 'translateX(-50%)',
      fontSize: '20px',
      fontWeight: '400',
      color: '#e9c46a',
      opacity: '0',
      transition: 'opacity 0.25s ease',
      textShadow: '0 2px 12px rgba(0,0,0,0.6)',
      letterSpacing: '0.1em',
    } as CSSStyleDeclaration);

    this.root.append(vignette, this.prompt, this.hint, this.label, this.combo);
    document.body.appendChild(this.root);

    window.addEventListener('keydown', (e) => {
      if (e.code === 'KeyZ') this.toggleZen();
    });
  }

  onStart() {
    this.prompt.style.opacity = '0';
    this.hint.style.opacity = '0.7';
    setTimeout(() => (this.hint.style.opacity = '0'), 6000);
  }

  // Show the name of the point of interest under the crosshair, or fade it out
  // when looking at nothing notable. Only swaps text on change, so the fade isn't
  // restarted every frame.
  setPoi(name: string | null, sub = '') {
    if (name === this.currentPoi) return;
    this.currentPoi = name;
    if (name) {
      this.labelName.textContent = name;
      this.labelSub.textContent = sub;
      this.label.style.opacity = '1';
    } else {
      this.label.style.opacity = '0';
    }
  }

  // Jump-chain feedback: shows the combo multiplier while it's building.
  setCombo(n: number) {
    if (n === this.currentCombo) return;
    this.currentCombo = n;
    if (n >= 2) {
      this.combo.textContent = `↑ ×${n}` + (n >= 5 ? '  slancio!' : '');
      this.combo.style.opacity = '1';
      this.combo.style.fontSize = `${18 + n * 2}px`;
    } else {
      this.combo.style.opacity = '0';
    }
  }

  private toggleZen() {
    this.zen = !this.zen;
    this.root.style.display = this.zen ? 'none' : 'block';
  }
}
