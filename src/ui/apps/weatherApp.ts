import {
  fetchAlkmaarWeather,
  sAlkmaarWeather,
} from '../../state/alkmaarWeather';
import { ICONS, weatherIconSvg } from '../icons';
import { createAppHeader } from './appHost';

export function mountWeatherApp(root: HTMLElement): () => void {
  const wrap = document.createElement('div');
  wrap.className = 'app-screen app-screen--weather';

  const header = createAppHeader({
    title: 'Weather',
    accentColor: '#FFFFFF',
    trailingHtml: `<button type="button" class="app-icon-btn" data-refresh-weather aria-label="Refresh Alkmaar weather">${ICONS.refresh}</button>`,
  });
  header
    .querySelector('[data-refresh-weather]')
    ?.addEventListener('click', () => {
      void fetchAlkmaarWeather();
    });
  wrap.append(header);

  const body = document.createElement('div');
  body.className = 'weather-app-body';
  body.innerHTML = `
    <div class="weather-app-inner">
      <div class="weather-app-kicker">JEREMY'S LOCATION</div>
      <h1 class="weather-app-city">Alkmaar</h1>
      <div class="weather-app-temp" data-wa-temp></div>
      <div class="weather-app-cond-row">
        <span class="weather-app-icon" data-wa-icon></span>
        <span class="weather-app-cond" data-wa-cond></span>
      </div>
      <div class="weather-app-hl" data-wa-hl></div>
      <div class="weather-stat-card">
        <div class="weather-stat">
          <span class="weather-stat-icon">${weatherIconSvg('wind')}</span>
          <span class="weather-stat-label">Wind</span>
          <span class="weather-stat-value" data-wa-wind></span>
        </div>
        <div class="weather-stat">
          <span class="weather-stat-icon">${ICONS.pin}</span>
          <span class="weather-stat-label">Region</span>
          <span class="weather-stat-value">North Holland</span>
        </div>
        <div class="weather-stat">
          <span class="weather-stat-icon">${ICONS.radio}</span>
          <span class="weather-stat-label">Source</span>
          <span class="weather-stat-value" data-wa-src></span>
        </div>
      </div>
    </div>
  `;

  const tempEl = body.querySelector<HTMLElement>('[data-wa-temp]')!;
  const iconEl = body.querySelector<HTMLElement>('[data-wa-icon]')!;
  const condEl = body.querySelector<HTMLElement>('[data-wa-cond]')!;
  const hlEl = body.querySelector<HTMLElement>('[data-wa-hl]')!;
  const windEl = body.querySelector<HTMLElement>('[data-wa-wind]')!;
  const srcEl = body.querySelector<HTMLElement>('[data-wa-src]')!;

  const sync = (): void => {
    const w = sAlkmaarWeather.value;
    tempEl.textContent = `${Math.round(w.temperature)}°`;
    iconEl.innerHTML = weatherIconSvg(w.icon);
    condEl.textContent = w.conditionLabel;
    hlEl.textContent = `H:${Math.round(w.tempMax)}°   L:${Math.round(w.tempMin)}°`;
    windEl.textContent = `${Math.round(w.windSpeedKmh)} km/h`;
    srcEl.textContent = w.isLive ? 'Live' : 'Cached';
  };

  sync();
  const unsub = sAlkmaarWeather.subscribe(sync);

  wrap.append(body);
  root.append(wrap);
  return unsub;
}
