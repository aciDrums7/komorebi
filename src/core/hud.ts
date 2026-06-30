// Minimal overlay. A soft vignette, a start prompt, and a one-line control hint
// that fades after you begin. Z toggles zen mode — every UI element vanishes for
// the "offline-phone" stillness the design calls for. Less is more.

export class Hud {
  private root: HTMLDivElement;
  private prompt: HTMLDivElement;
  private hint: HTMLDivElement;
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
    this.hint.textContent = 'WASD move · mouse look · shift run · space jump · Z zen';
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

    this.root.append(vignette, this.prompt, this.hint);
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

  private toggleZen() {
    this.zen = !this.zen;
    this.root.style.display = this.zen ? 'none' : 'block';
  }
}
