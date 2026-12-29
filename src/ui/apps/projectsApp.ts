import { PORTFOLIO_PROJECTS } from '../../data/portfolio';
import { trackEvent } from '../../state/analytics';
import { ICONS } from '../icons';
import { createAppHeader } from './appHost';

export function mountProjectsApp(root: HTMLElement): void {
  const wrap = document.createElement('div');
  wrap.className = 'app-screen app-screen--dark';

  wrap.append(
    createAppHeader({
      title: 'Projects',
      accentColor: 'var(--apple-orange)',
    }),
  );

  const body = document.createElement('div');
  body.className = 'app-scroll info-body';
  body.innerHTML = `
    <div class="info-inner proj-card-list">
      ${PORTFOLIO_PROJECTS.map((p) => {
        const inner = `
          <div class="proj-card-head">
            <span class="proj-dot" style="background:${p.accent}"></span>
            <h3 class="proj-card-title">${p.name}</h3>
            <span class="proj-badge" style="color:${p.accent};background:${p.accentTint}">${p.status}</span>
          </div>
          <div class="proj-card-tagline">${p.tagline}</div>
          <p class="proj-card-desc">${p.description}</p>
          ${
            p.url
              ? `<div class="proj-card-cta"><span>Visit ${p.url.replace('https://', '')}</span><span class="proj-card-ext">${ICONS.external}</span></div>`
              : ''
          }
        `;
        return p.url
          ? `<a class="proj-card proj-card--link" href="${p.url}" target="_blank" rel="noopener noreferrer" data-track-url="${p.url}">${inner}</a>`
          : `<article class="proj-card">${inner}</article>`;
      }).join('')}
    </div>
  `;

  body.addEventListener('click', (e) => {
    const card = (e.target as HTMLElement).closest<HTMLElement>(
      '[data-track-url]',
    );
    if (card?.dataset.trackUrl) {
      trackEvent('external_link_click', { url: card.dataset.trackUrl });
    }
  });

  wrap.append(body);
  root.append(wrap);
}
