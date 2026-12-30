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

      <article class="about-story-card">
        <h2 class="about-story-heading">Hey, I'm Jeremy.</h2>
        <p>
          I live in Alkmaar, The Netherlands, and during my day job (and plenty
          of night shifts) I work as a train dispatcher. Whenever things go
          quiet on shift, I pull out my laptop to code, tinker, and learn new
          stuff. Coding is genuinely a hobby for me, not a checkbox on a resume.
        </p>
        <p>
          It all started out of curiosity and a bit of frustration. Apps never
          quite did what I wanted them to do, and I got tired of everything
          forcing me to create an account, click away cookie banners, and hand
          over my data just to use something simple. That sent me down the
          Flutter and Nostr rabbit hole. These days I try to build my apps and
          websites the way the internet used to feel: made by people, for
          people. No cookies, no accounts, no invasive tracking.
        </p>
        <p>
          For the record, I am from the pre-AI era. I love testing out modern AI
          tools too, but I actually know how to write code myself. I care about
          proper architecture, clean state management, fast load times, and
          keeping code DRY. That hasn't changed just because AI showed up.
        </p>
        <p>
          Away from the keyboard, life stays pretty busy. I have a wife (who
          runs her own dance school as an entrepreneur) and two kids, so there
          is never a dull moment at home. In between family life and shifts,
          you'll probably find me in the gym, unwinding with a good glass of
          whisky, or getting way too excited about trying out the latest gadgets
          and fresh software before everyone else.
        </p>
        <p>
          Feel free to poke around my phone and see what I'm up to on this
          corner of the internet. If you ever want to chat about Flutter, Nostr,
          GYMPLY, or whatever you're building, my inbox is always open.
        </p>
      </article>

      <h2 class="proj-section-label">LINKS &amp; DETAILS</h2>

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
        <a class="info-card info-card--link" href="mailto:${PORTFOLIO_LINKS.emailAddress}" data-track-url="mailto:${PORTFOLIO_LINKS.emailAddress}">
          <span class="info-accent" style="background:var(--apple-orange)"></span>
          <span class="info-card-copy">
            <span class="info-card-label">EMAIL</span>
            <span class="info-card-value">${PORTFOLIO_LINKS.emailAddress}</span>
            <span class="info-card-detail">Always open for Flutter, Nostr &amp; app chats</span>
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
