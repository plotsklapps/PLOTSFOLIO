import { sActiveApp, type ActiveApp } from '../../state/store';
import { ICONS } from '../icons';

export interface AppHeaderOptions {
  title: string;
  accentColor?: string;
  backLabel?: string;
  onBack?: () => void;
  trailingHtml?: string;
}

export function createAppHeader(opts: AppHeaderOptions): HTMLElement {
  const accent = opts.accentColor ?? 'var(--apple-blue)';
  const backLabel = opts.backLabel ?? 'Home';

  const header = document.createElement('header');
  header.className = 'app-header';
  header.innerHTML = `
    <button type="button" class="app-back-btn" style="color:${accent}" data-app-back>
      <span class="app-back-chev">${ICONS.chevronLeft}</span>
      <span>${backLabel}</span>
    </button>
    <h2 class="app-header-title">${opts.title}</h2>
    <div class="app-header-trailing">${opts.trailingHtml ?? ''}</div>
  `;

  header.querySelector('[data-app-back]')?.addEventListener('click', () => {
    if (opts.onBack) {
      opts.onBack();
    } else {
      sActiveApp.value = 'none';
    }
  });

  return header;
}

export type AppMountFn = (root: HTMLElement) => (() => void) | void;

export function mountAppHost(
  container: HTMLElement,
  registry: Record<Exclude<ActiveApp, 'none'>, AppMountFn>,
): void {
  let cleanupCurrent: (() => void) | null = null;
  let renderedApp: ActiveApp = 'none';
  let hideTimer: number | null = null;

  const content = document.createElement('div');
  content.className = 'app-host-content';

  const homeBarBtn = document.createElement('button');
  homeBarBtn.type = 'button';
  homeBarBtn.className = 'app-home-bar-btn';
  homeBarBtn.setAttribute('aria-label', 'Return to Home Screen');
  homeBarBtn.innerHTML = '<span class="home-indicator"></span>';
  homeBarBtn.addEventListener('click', () => {
    sActiveApp.value = 'none';
  });

  container.append(content, homeBarBtn);

  const unmountContent = (): void => {
    if (cleanupCurrent) {
      cleanupCurrent();
      cleanupCurrent = null;
    }
    content.innerHTML = '';
    renderedApp = 'none';
  };

  sActiveApp.subscribe((next) => {
    if (hideTimer !== null) {
      window.clearTimeout(hideTimer);
      hideTimer = null;
    }

    if (next === 'none') {
      container.classList.remove('is-open');
      container.setAttribute('aria-hidden', 'true');
      hideTimer = window.setTimeout(() => {
        if (sActiveApp.value === 'none') {
          unmountContent();
        }
      }, 340);
      return;
    }

    if (renderedApp !== next) {
      unmountContent();
      renderedApp = next;
      const cleanup = registry[next](content);
      cleanupCurrent = typeof cleanup === 'function' ? cleanup : null;
    }

    container.setAttribute('aria-hidden', 'false');
    // Force layout frame so CSS spring opens cleanly from scale 0.94 -> 1.
    void container.offsetWidth;
    container.classList.add('is-open');
  });

  window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && sActiveApp.value !== 'none') {
      sActiveApp.value = 'none';
    }
  });
}
