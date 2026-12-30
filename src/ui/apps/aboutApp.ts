import { PORTFOLIO_LINKS, PROFILE_ENTRIES } from '../../data/portfolio';
import { sAlkmaarTime } from '../../state/alkmaarTime';
import { trackEvent } from '../../state/analytics';
import { ICONS } from '../icons';
import { createAppHeader } from './appHost';

export function mountAboutApp(root: HTMLElement): () => void {
  const wrap = document.createElement('div');
  wrap.className = 'app-screen app-screen--dark';

  wrap.append(
    createAppHeader({
      title: 'About Jeremy',
      accentColor: 'var(--apple-blue-light)',
    }),
  );

  const hero = PROFILE_ENTRIES[0];
  const detailEntries = PROFILE_ENTRIES.slice(1);

  const body = document.createElement('div');
  body.className = 'app-scroll info-body';
  body.innerHTML = `
    <div class="info-inner">
      <div class="about-brand-banner">
        <img
          class="about-brand-logo"
          src="/brand/logo-horizontal.png"
          alt="plotsklapps official logo"
        />
      </div>

      <div class="about-hero-row">
        <div class="about-avatar" aria-hidden="true">
          <img src="/brand/icon-p.png" alt="" width="40" height="40" />
        </div>
        <div class="about-hero-copy">
          <div class="about-date" data-about-date></div>
          <h1 class="about-name">${hero.title}</h1>
          <p class="about-sub">${hero.detail}</p>
        </div>
      </div>

      <div class="info-card-list">
        ${detailEntries
          .map((e) => {
            const clickable = Boolean(e.url);
            return clickable
              ? `<a class="info-card info-card--link" href="${e.url}" target="_blank" rel="me noopener noreferrer" data-track-url="${e.url}">
                  <span class="info-accent" style="background:${e.accent}"></span>
                  <span class="info-card-copy">
                    <span class="info-card-label">${e.fullLabel}</span>
                    <span class="info-card-value">${e.title}</span>
                    <span class="info-card-detail">${e.detail}</span>
                  </span>
                  <span class="info-card-ext">${ICONS.external}</span>
                </a>`
              : `<div class="info-card">
                  <span class="info-accent" style="background:${e.accent}"></span>
                  <span class="info-card-copy">
                    <span class="info-card-label">${e.fullLabel}</span>
                    <span class="info-card-value">${e.title}</span>
                    <span class="info-card-detail">${e.detail}</span>
                  </span>
                </div>`;
          })
          .join('')}
        <a class="info-card info-card--link" href="${PORTFOLIO_LINKS.x}" target="_blank" rel="me noopener noreferrer" data-track-url="${PORTFOLIO_LINKS.x}">
          <span class="info-accent" style="background:var(--apple-blue)"></span>
          <span class="info-card-copy">
            <span class="info-card-label">SOCIALS</span>
            <span class="info-card-value">x.com/plotsklapps · @gymply.app</span>
            <span class="info-card-detail">Tap to open X profile</span>
          </span>
          <span class="info-card-ext">${ICONS.external}</span>
        </a>
      </div>
    </div>
  `;

  body.addEventListener('click', (e) => {
    const link = (e.target as HTMLElement).closest<HTMLElement>(
      '[data-track-url]',
    );
    if (link?.dataset.trackUrl) {
      trackEvent('external_link_click', { url: link.dataset.trackUrl });
    }
  });

  const dateEl = body.querySelector<HTMLElement>('[data-about-date]')!;
  const syncDate = (): void => {
    dateEl.textContent = sAlkmaarTime.value.fullDate.toUpperCase();
  };
  syncDate();
  const unsub = sAlkmaarTime.subscribe(syncDate);

  wrap.append(body);
  root.append(wrap);
  return unsub;
}
