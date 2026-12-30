import {
  PORTFOLIO_LINKS,
  PORTFOLIO_PROJECTS,
  PROFILE_ENTRIES,
} from '../data/portfolio';
import { sAlkmaarTime } from '../state/alkmaarTime';
import { sAlkmaarWeather } from '../state/alkmaarWeather';
import { trackEvent } from '../state/analytics';
import { sActiveApp, sFocusGymply, type ActiveApp } from '../state/store';
import { APP_ICONS, ICONS, weatherIconSvg } from './icons';

function buildAmsClockSvg(): string {
  const ticks: string[] = [];
  for (let i = 0; i < 60; i++) {
    const angle = (i * 6 * Math.PI) / 180;
    const isHour = i % 5 === 0;
    const rOuter = 90;
    const rInner = isHour ? 80 : 84;
    const x1 = 100 + Math.sin(angle) * rInner;
    const y1 = 100 - Math.cos(angle) * rInner;
    const x2 = 100 + Math.sin(angle) * rOuter;
    const y2 = 100 - Math.cos(angle) * rOuter;
    ticks.push(
      `<line x1="${x1.toFixed(1)}" y1="${y1.toFixed(1)}" x2="${x2.toFixed(1)}" y2="${y2.toFixed(1)}" stroke="rgba(255,255,255,${isHour ? '0.68' : '0.22'})" stroke-width="${isHour ? '2.2' : '1.2'}" stroke-linecap="round"/>`,
    );
  }

  const numbers: string[] = [];
  for (let h = 1; h <= 12; h++) {
    const angle = ((h * 30 - 90) * Math.PI) / 180;
    const r = 64;
    const x = 100 + Math.cos(angle) * r;
    const y = 100 + Math.sin(angle) * r;
    numbers.push(
      `<text x="${x.toFixed(1)}" y="${y.toFixed(1)}" text-anchor="middle" dominant-baseline="central" fill="rgba(255,255,255,0.94)" font-size="18.5" font-weight="600">${h}</text>`,
    );
  }

  return `<svg class="ams-clock-svg" viewBox="0 0 200 200" aria-hidden="true">
    <circle cx="100" cy="100" r="95" fill="#1C1C1E"/>
    ${ticks.join('')}
    ${numbers.join('')}
    <text x="100" y="68" text-anchor="middle" dominant-baseline="central" fill="rgba(255,255,255,0.62)" font-size="14" font-weight="600" letter-spacing="0.8">AMS</text>
    <g data-clock-hour transform="rotate(0 100 100)">
      <line x1="100" y1="100" x2="100" y2="54" stroke="#FFFFFF" stroke-width="5.6" stroke-linecap="round"/>
    </g>
    <g data-clock-min transform="rotate(0 100 100)">
      <line x1="100" y1="100" x2="100" y2="30" stroke="#FFFFFF" stroke-width="4" stroke-linecap="round"/>
    </g>
    <g data-clock-sec transform="rotate(0 100 100)">
      <line x1="100" y1="115" x2="100" y2="23" stroke="#FF9F0A" stroke-width="1.9" stroke-linecap="round"/>
    </g>
    <circle cx="100" cy="100" r="4.6" fill="#FF9F0A"/>
    <circle cx="100" cy="100" r="2" fill="#1C1C1E"/>
  </svg>`;
}

export function mountHomeScreen(container: HTMLElement): void {
  const calendarRows = PROFILE_ENTRIES.map(
    (entry) => `
      <div class="cal-row">
        <span class="cal-tag">${entry.shortTag}</span>
        <span class="cal-bar" style="background:${entry.accent}"></span>
        <span class="cal-copy">
          <span class="cal-title">${entry.title}</span>
          <span class="cal-sub">${entry.subtitle}</span>
        </span>
      </div>
    `,
  ).join('');

  const projectRows = PORTFOLIO_PROJECTS.map(
    (p) => `
      <div class="proj-row">
        <span class="proj-ring" style="border-color:${p.accent}"></span>
        <span class="proj-name">${p.name}</span>
        ${p.status === 'Featured' ? '<span class="proj-featured-pill">★ App</span>' : ''}
        <span class="proj-tag">${p.tagline}</span>
      </div>
    `,
  ).join('');

  container.innerHTML = `
    <h1 class="sr-only">Jeremy Huchshorn (plotsklapps) — Flutter &amp; Dart Developer Portfolio</h1>
    <div class="home-scroll">
      <div class="home-grid">
        <div class="home-col-left">
          <button type="button" class="liquid-glass widget-calendar" data-open-app="about" aria-label="Open About Jeremy">
            <div class="cal-left">
              <div class="cal-weekday" data-cal-weekday></div>
              <div class="cal-day" data-cal-day></div>
              <div class="cal-footer">
                <div class="cal-brand-badge">
                  <img src="/brand/logo-vertical.png" alt="plotsklapps logo" />
                </div>
                <div class="cal-footer-city">Alkmaar, NL</div>
              </div>
            </div>
            <div class="cal-right">${calendarRows}</div>
          </button>

          <div class="home-square-pair">
            <button type="button" class="liquid-glass widget-clock" data-open-app="clock" aria-label="Open Clock and Alarms">
              ${buildAmsClockSvg()}
            </button>

            <button type="button" class="widget-weather" data-open-app="weather" aria-label="Open Alkmaar Weather">
              <div class="weather-top">
                <div class="weather-city">
                  <span>Alkmaar</span>
                  <span class="weather-loc-icon">${ICONS.locationArrow}</span>
                </div>
                <div class="weather-temp" data-w-temp>8°</div>
              </div>
              <div class="weather-bottom">
                <span class="weather-icon" data-w-icon>${weatherIconSvg('wind')}</span>
                <div class="weather-cond" data-w-cond>Wind</div>
                <div class="weather-hl" data-w-hl>H:9° L:5°</div>
              </div>
            </button>
          </div>
        </div>

        <div class="home-col-right">
          <button type="button" class="liquid-glass widget-projects" data-open-app="projects" aria-label="Open Projects">
            <div class="proj-head">
              <span class="proj-heading">Projects</span>
              <span class="proj-count">${PORTFOLIO_PROJECTS.length}</span>
            </div>
            <div class="proj-list">${projectRows}</div>
          </button>

          <div class="home-socials">
            <button type="button" class="app-tile" data-open-gymply aria-label="Open GYMPLY project">
              <span class="app-squircle app-squircle--gymply">
                <img src="/gymply/icon.png" alt="GYMPLY app icon" width="64" height="64" />
              </span>
              <span class="app-label">GYMPLY.</span>
            </button>
            <a class="app-tile" href="${PORTFOLIO_LINKS.x}" target="_blank" rel="me noopener noreferrer" data-track-url="${PORTFOLIO_LINKS.x}" aria-label="Open X @plotsklapps">
              <span class="app-squircle">${APP_ICONS.x}</span>
              <span class="app-label">X</span>
            </a>
            <a class="app-tile" href="${PORTFOLIO_LINKS.github}" target="_blank" rel="me noopener noreferrer" data-track-url="${PORTFOLIO_LINKS.github}" aria-label="Open GitHub plotsklapps">
              <span class="app-squircle">${APP_ICONS.github}</span>
              <span class="app-label">GitHub</span>
            </a>
            <a class="app-tile" href="${PORTFOLIO_LINKS.instagram}" target="_blank" rel="me noopener noreferrer" data-track-url="${PORTFOLIO_LINKS.instagram}" aria-label="Open Instagram @gymply.app">
              <span class="app-squircle">${APP_ICONS.instagram}</span>
              <span class="app-label">Instagram</span>
            </a>
          </div>
        </div>
      </div>
    </div>

    <div class="home-dock-wrap">
      <div class="home-page-pill" aria-hidden="true">
        <span class="home-page-dot"></span>
      </div>
      <nav class="liquid-glass home-dock" aria-label="App Dock">
        <button type="button" class="dock-btn" data-open-app="messages" aria-label="Open Messages">
          <span class="app-squircle app-squircle--dock">${APP_ICONS.messages}</span>
        </button>
        <button type="button" class="dock-btn" data-open-app="notes" aria-label="Open Notes">
          <span class="app-squircle app-squircle--dock">${APP_ICONS.notes}</span>
        </button>
        <button type="button" class="dock-btn" data-open-app="calculator" aria-label="Open Calculator">
          <span class="app-squircle app-squircle--dock">${APP_ICONS.calculator}</span>
        </button>
        <button type="button" class="dock-btn" data-open-app="photos" aria-label="Open Photos">
          <span class="app-squircle app-squircle--dock">${APP_ICONS.photos}</span>
        </button>
      </nav>
      <div class="home-indicator" aria-hidden="true"></div>
    </div>
  `;

  const weekdayEl = container.querySelector<HTMLElement>('[data-cal-weekday]')!;
  const dayEl = container.querySelector<HTMLElement>('[data-cal-day]')!;
  const hourHand = container.querySelector<SVGGElement>('[data-clock-hour]')!;
  const minHand = container.querySelector<SVGGElement>('[data-clock-min]')!;
  const secHand = container.querySelector<SVGGElement>('[data-clock-sec]')!;
  const wTemp = container.querySelector<HTMLElement>('[data-w-temp]')!;
  const wIcon = container.querySelector<HTMLElement>('[data-w-icon]')!;
  const wCond = container.querySelector<HTMLElement>('[data-w-cond]')!;
  const wHl = container.querySelector<HTMLElement>('[data-w-hl]')!;

  const syncTime = (): void => {
    const t = sAlkmaarTime.value;
    weekdayEl.textContent = t.weekdayLong;
    dayEl.textContent = String(t.day);

    const secDeg = t.second * 6;
    const minDeg = (t.minute + t.second / 60) * 6;
    const hourDeg = ((t.hour % 12) + t.minute / 60) * 30;
    hourHand.setAttribute('transform', `rotate(${hourDeg.toFixed(2)} 100 100)`);
    minHand.setAttribute('transform', `rotate(${minDeg.toFixed(2)} 100 100)`);
    secHand.setAttribute('transform', `rotate(${secDeg.toFixed(2)} 100 100)`);
  };

  const syncWeather = (): void => {
    const w = sAlkmaarWeather.value;
    wTemp.textContent = `${Math.round(w.temperature)}°`;
    wIcon.innerHTML = weatherIconSvg(w.icon);
    wCond.textContent = w.conditionLabel;
    wHl.textContent = `H:${Math.round(w.tempMax)}° L:${Math.round(w.tempMin)}°`;
  };

  container.addEventListener('click', (e) => {
    const target = e.target as HTMLElement;
    if (target.closest('[data-open-gymply]')) {
      trackEvent('gymply_home_icon_tap');
      sFocusGymply.value = true;
      sActiveApp.value = 'projects';
      return;
    }

    const appBtn = target.closest<HTMLElement>('[data-open-app]');
    if (appBtn) {
      const app = appBtn.dataset.openApp as ActiveApp;
      if (app && app !== 'none') {
        sActiveApp.value = app;
      }
      return;
    }

    const trackedLink = target.closest<HTMLElement>('[data-track-url]');
    if (trackedLink?.dataset.trackUrl) {
      trackEvent('external_link_click', { url: trackedLink.dataset.trackUrl });
    }
  });

  syncTime();
  syncWeather();
  sAlkmaarTime.subscribe(syncTime);
  sAlkmaarWeather.subscribe(syncWeather);
}
