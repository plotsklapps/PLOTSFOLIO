import { GYMPLY_SHOWCASE, PORTFOLIO_PROJECTS } from '../../data/portfolio';
import { trackEvent } from '../../state/analytics';
import { sFocusGymply } from '../../state/store';
import { ICONS } from '../icons';
import { createAppHeader } from './appHost';

export function mountProjectsApp(root: HTMLElement): () => void {
  const wrap = document.createElement('div');
  wrap.className = 'app-screen app-screen--dark';

  wrap.append(
    createAppHeader({
      title: 'Projects',
      accentColor: '#FCB075',
    }),
  );

  const otherProjects = PORTFOLIO_PROJECTS.filter((p) => p.name !== 'GYMPLY');
  const g = GYMPLY_SHOWCASE;

  const body = document.createElement('div');
  body.className = 'app-scroll info-body';
  body.innerHTML = `
    <div class="info-inner">
      <section class="gymply-hero" aria-label="Featured project GYMPLY">
        <div class="gymply-hero-glow" aria-hidden="true"></div>

        <div class="gymply-eyebrow-row">
          <span class="gymply-eyebrow">${g.eyebrow}</span>
          <span class="gymply-live-pill">Live on 4 Platforms</span>
        </div>

        <div class="gymply-header">
          <img
            class="gymply-app-icon"
            src="${g.iconSrc}"
            alt="GYMPLY app icon"
            width="56"
            height="56"
          />
          <div class="gymply-title-block">
            <h1 class="gymply-wordmark">${g.name}</h1>
            <p class="gymply-headline">${g.headline}</p>
          </div>
          <a
            class="gymply-get-btn"
            href="${g.websiteUrl}"
            target="_blank"
            rel="noopener noreferrer"
            data-track-url="${g.websiteUrl}"
          >
            <span>gymply.org</span>
            <span class="gymply-get-ext">${ICONS.external}</span>
          </a>
        </div>

        <p class="gymply-pitch">${g.pitch}</p>

        <div class="gymply-pills">
          ${g.highlights.map((h) => `<span class="gymply-pill">${h}</span>`).join('')}
        </div>

        <div class="gymply-screens" role="region" aria-label="GYMPLY screenshots">
          ${g.screenshots
            .map(
              (shot, i) => `
                <button
                  type="button"
                  class="gymply-shot-card"
                  data-zoom-shot="${i}"
                  aria-label="Inspect GYMPLY screenshot: ${shot.caption}"
                >
                  <img
                    src="${shot.src}"
                    alt="${shot.alt}"
                    loading="eager"
                    decoding="async"
                  />
                  <span class="gymply-shot-cap">${shot.caption}</span>
                </button>
              `,
            )
            .join('')}
        </div>

        <div class="gymply-stores">
          ${g.platforms
            .map(
              (plat) => `
                <a
                  class="gymply-badge-link"
                  href="${plat.url}"
                  target="_blank"
                  rel="noopener noreferrer"
                  data-track-url="${plat.url}"
                  aria-label="${plat.alt}"
                >
                  <img
                    class="gymply-badge-img"
                    src="${plat.badgeSrc}"
                    alt="${plat.alt}"
                    decoding="async"
                  />
                </a>
              `,
            )
            .join('')}
        </div>

        <div class="gymply-footer-links">
          <a
            href="${g.apkUrl}"
            target="_blank"
            rel="noopener noreferrer"
            data-track-url="${g.apkUrl}"
          >
            Direct Android APK
          </a>
          <span aria-hidden="true">·</span>
          <a
            href="https://instagram.com/gymply.app"
            target="_blank"
            rel="me noopener noreferrer"
            data-track-url="https://instagram.com/gymply.app"
          >
            @gymply.app on Instagram
          </a>
        </div>
      </section>

      <h2 class="proj-section-label">MORE PROJECTS</h2>

      <div class="proj-card-list">
        ${otherProjects
          .map(
            (p) => `
              <article class="proj-card">
                <div class="proj-card-head">
                  <span class="proj-dot" style="background:${p.accent}"></span>
                  <h3 class="proj-card-title">${p.name}</h3>
                  <span class="proj-badge" style="color:${p.accent};background:${p.accentTint}">${p.status}</span>
                </div>
                <div class="proj-card-tagline">${p.tagline}</div>
                <p class="proj-card-desc">${p.description}</p>
              </article>
            `,
          )
          .join('')}
      </div>
    </div>
  `;

  // Fullscreen zoom viewer for tapping any GYMPLY screenshot.
  const zoomModal = document.createElement('div');
  zoomModal.className = 'gymply-zoom-modal';
  zoomModal.setAttribute('aria-hidden', 'true');

  let activeShotIndex: number | null = null;

  const renderZoom = (): void => {
    if (activeShotIndex === null) {
      zoomModal.classList.remove('is-open');
      zoomModal.setAttribute('aria-hidden', 'true');
      return;
    }
    const shot = g.screenshots[activeShotIndex];
    const canPrev = activeShotIndex > 0;
    const canNext = activeShotIndex < g.screenshots.length - 1;

    zoomModal.innerHTML = `
      <div class="gymply-zoom-top">
        <span class="gymply-zoom-cap">${shot.caption}</span>
        <button type="button" class="gymply-zoom-close" data-zoom-close aria-label="Close preview">${ICONS.close}</button>
      </div>
      <div class="gymply-zoom-stage">
        ${canPrev ? `<button type="button" class="lb-nav lb-nav--prev" data-zoom-prev aria-label="Previous screenshot">${ICONS.chevronLeft}</button>` : ''}
        <img class="gymply-zoom-img" src="${shot.src}" alt="${shot.alt}" />
        ${canNext ? `<button type="button" class="lb-nav lb-nav--next" data-zoom-next aria-label="Next screenshot">${ICONS.chevronRight}</button>` : ''}
      </div>
      <div class="gymply-zoom-cta-row">
        <a class="gymply-zoom-cta" href="${g.websiteUrl}" target="_blank" rel="noopener noreferrer" data-track-url="${g.websiteUrl}">
          Explore GYMPLY at gymply.org
        </a>
      </div>
    `;

    zoomModal.setAttribute('aria-hidden', 'false');
    requestAnimationFrame(() => zoomModal.classList.add('is-open'));
  };

  body.addEventListener('click', (e) => {
    const target = e.target as HTMLElement;
    const tracked = target.closest<HTMLElement>('[data-track-url]');
    if (tracked?.dataset.trackUrl) {
      trackEvent('external_link_click', { url: tracked.dataset.trackUrl });
      return;
    }
    const shotBtn = target.closest<HTMLElement>('[data-zoom-shot]');
    if (shotBtn?.dataset.zoomShot !== undefined) {
      activeShotIndex = Number(shotBtn.dataset.zoomShot);
      trackEvent('gymply_screenshot_zoom', { index: activeShotIndex });
      renderZoom();
    }
  });

  zoomModal.addEventListener('click', (e) => {
    const target = e.target as HTMLElement;
    const tracked = target.closest<HTMLElement>('[data-track-url]');
    if (tracked?.dataset.trackUrl) {
      trackEvent('external_link_click', { url: tracked.dataset.trackUrl });
      return;
    }
    if (target.closest('[data-zoom-close]') || target === zoomModal) {
      activeShotIndex = null;
      renderZoom();
      return;
    }
    if (target.closest('[data-zoom-prev]') && activeShotIndex !== null) {
      activeShotIndex = Math.max(0, activeShotIndex - 1);
      renderZoom();
      return;
    }
    if (target.closest('[data-zoom-next]') && activeShotIndex !== null) {
      activeShotIndex = Math.min(g.screenshots.length - 1, activeShotIndex + 1);
      renderZoom();
    }
  });

  const onKeyDown = (e: KeyboardEvent): void => {
    if (activeShotIndex === null) return;
    if (e.key === 'Escape') {
      e.stopPropagation();
      activeShotIndex = null;
      renderZoom();
    } else if (e.key === 'ArrowLeft' && activeShotIndex > 0) {
      activeShotIndex -= 1;
      renderZoom();
    } else if (
      e.key === 'ArrowRight' &&
      activeShotIndex < g.screenshots.length - 1
    ) {
      activeShotIndex += 1;
      renderZoom();
    }
  };
  window.addEventListener('keydown', onKeyDown, true);

  wrap.append(body, zoomModal);
  root.append(wrap);

  // If opened from the Home Screen GYMPLY. icon, scroll cleanly to top and
  // trigger a crisp spotlight focus highlight on the GYMPLY hero card.
  const triggerGymplyFocus = (): void => {
    if (!sFocusGymply.value) return;
    sFocusGymply.value = false;
    body.scrollTop = 0;
    const hero = body.querySelector<HTMLElement>('.gymply-hero');
    if (hero) {
      hero.classList.remove('is-focused');
      void hero.offsetWidth;
      hero.classList.add('is-focused');
    }
  };
  triggerGymplyFocus();
  const unsubFocus = sFocusGymply.subscribe(triggerGymplyFocus);

  return () => {
    unsubFocus();
    window.removeEventListener('keydown', onKeyDown, true);
  };
}
