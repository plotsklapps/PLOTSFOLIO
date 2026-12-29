import { sAlkmaarTime } from '../state/alkmaarTime';
import { sBattery } from '../state/battery';
import { sActiveApp, sFormFactor, sIsLocked } from '../state/store';
import { ICONS } from './icons';

function renderBatteryMarkup(level: number, charging: boolean): string {
  const clamped = Math.max(5, Math.min(100, level));
  const fillColor = charging
    ? '#30D158'
    : clamped <= 20
      ? '#FF453A'
      : '#FFFFFF';
  return `<span class="sb-battery" aria-label="Battery ${level}%">
    <span class="sb-battery-shell">
      <span class="sb-battery-fill" style="width:${clamped}%;background:${fillColor}"></span>
    </span>
    <span class="sb-battery-cap"></span>
  </span>`;
}

export function mountStatusBar(container: HTMLElement): void {
  const render = (): void => {
    const isIpad = sFormFactor.value === 'ipadMini8';
    const locked = sIsLocked.value;
    const time = sAlkmaarTime.value;
    const bat = sBattery.value;

    if (isIpad) {
      container.className = 'status-bar status-bar--ipad';
      container.innerHTML = `
        <div class="sb-left">
          <span class="sb-time">${time.hm}</span>
          <span class="sb-date">${time.statusDate}</span>
          <span class="sb-loc">${ICONS.locationArrow}</span>
        </div>
        <div class="sb-right">
          ${
            !locked
              ? `<button type="button" class="sb-lock-pill" data-action="lock" aria-label="Lock iPad">
                   <span class="sb-lock-icon">${ICONS.lock}</span>
                   <span>Lock</span>
                 </button>`
              : ''
          }
          <span class="sb-wifi">${ICONS.wifi}</span>
          <span class="sb-bat-pct">${bat.level}%</span>
          ${renderBatteryMarkup(bat.level, bat.charging)}
        </div>
      `;
    } else {
      container.className = 'status-bar status-bar--iphone';
      container.innerHTML = `
        <div class="sb-left">
          <span class="sb-time">${time.hm}</span>
          <span class="sb-loc">${ICONS.locationArrow}</span>
        </div>
        <button type="button" class="dynamic-island" data-action="lock" aria-label="${
          locked ? 'Dynamic Island' : 'Lock iPhone'
        }">
          <span class="di-camera"></span>
        </button>
        <div class="sb-right">
          <span class="sb-signal">${ICONS.signal}</span>
          <span class="sb-wifi">${ICONS.wifi}</span>
          ${renderBatteryMarkup(bat.level, bat.charging)}
        </div>
      `;
    }
  };

  container.addEventListener('click', (e) => {
    const target = (e.target as HTMLElement).closest('[data-action="lock"]');
    if (!target) return;
    if (!sIsLocked.value) {
      sActiveApp.value = 'none';
      sIsLocked.value = true;
    }
  });

  render();
  sAlkmaarTime.subscribe(render);
  sBattery.subscribe(render);
  sIsLocked.subscribe(render);
  sFormFactor.subscribe(render);
}
