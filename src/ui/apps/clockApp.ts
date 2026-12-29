import type { ClockAlarm } from '../../data/portfolio';
import { formatAlkmaarOffsetHm, sAlkmaarTime } from '../../state/alkmaarTime';
import { trackEvent } from '../../state/analytics';
import { sAlarms } from '../../state/store';
import { ICONS } from '../icons';
import { createAppHeader } from './appHost';

type ClockTab = 'alarms' | 'timers';

function formatHm(h: number, m: number): string {
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
}

function formatDuration(totalSec: number): string {
  const h = Math.floor(totalSec / 3600);
  const m = Math.floor((totalSec % 3600) / 60);
  const s = totalSec % 60;
  const mm = String(m).padStart(2, '0');
  const ss = String(s).padStart(2, '0');
  return h > 0 ? `${String(h).padStart(2, '0')}:${mm}:${ss}` : `${mm}:${ss}`;
}

function escapeHtml(text: string): string {
  return text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');
}

function buildOptions(max: number, selected: number, pad: boolean): string {
  const out: string[] = [];
  for (let i = 0; i <= max; i++) {
    const label = pad ? String(i).padStart(2, '0') : String(i);
    out.push(
      `<option value="${i}"${i === selected ? ' selected' : ''}>${label}</option>`,
    );
  }
  return out.join('');
}

export function mountClockApp(root: HTMLElement): () => void {
  const wrap = document.createElement('div');
  wrap.className = 'app-screen app-screen--oled clock-app';

  let tab: ClockTab = 'alarms';
  let showingAddModal = false;
  let draftHour = sAlkmaarTime.value.hour;
  let draftMinute = sAlkmaarTime.value.minute;

  // Silent countdown timer state.
  let pickedH = 0;
  let pickedM = 1;
  let pickedS = 0;
  let totalSeconds = 0;
  let remainingSeconds = 0;
  let timerRunning = false;
  let timerPaused = false;
  let timerFinished = false;
  let tickInterval: number | null = null;

  const headerSlot = document.createElement('div');
  const contentSlot = document.createElement('div');
  contentSlot.className = 'app-scroll clock-content';
  const tabBar = document.createElement('nav');
  tabBar.className = 'clock-tabbar';
  const modalSlot = document.createElement('div');

  const stopTicker = (): void => {
    if (tickInterval !== null) {
      window.clearInterval(tickInterval);
      tickInterval = null;
    }
  };

  const startTicker = (): void => {
    stopTicker();
    tickInterval = window.setInterval(() => {
      if (remainingSeconds <= 1) {
        stopTicker();
        remainingSeconds = 0;
        timerRunning = false;
        timerPaused = false;
        timerFinished = true;
      } else {
        remainingSeconds -= 1;
      }
      if (tab === 'timers') renderContent();
    }, 1000);
  };

  const startTimer = (overrideSeconds?: number): void => {
    const secs = overrideSeconds ?? pickedH * 3600 + pickedM * 60 + pickedS;
    if (secs <= 0) return;
    trackEvent('clock_start_timer', { seconds: secs });
    totalSeconds = secs;
    remainingSeconds = secs;
    timerRunning = true;
    timerPaused = false;
    timerFinished = false;
    startTicker();
    renderContent();
  };

  const togglePause = (): void => {
    if (timerPaused) {
      timerPaused = false;
      timerRunning = true;
      startTicker();
    } else {
      stopTicker();
      timerPaused = true;
      timerRunning = false;
    }
    renderContent();
  };

  const cancelTimer = (): void => {
    stopTicker();
    timerRunning = false;
    timerPaused = false;
    timerFinished = false;
    remainingSeconds = 0;
    totalSeconds = 0;
    renderContent();
  };

  const renderHeader = (): void => {
    headerSlot.innerHTML = '';
    const header = createAppHeader({
      title: tab === 'alarms' ? 'Alarms' : 'Timers',
      accentColor: 'var(--apple-orange)',
      trailingHtml:
        tab === 'alarms'
          ? `<button type="button" class="app-icon-btn" style="color:var(--apple-orange)" data-add-alarm aria-label="Add alarm">${ICONS.plus}</button>`
          : '',
    });
    header.querySelector('[data-add-alarm]')?.addEventListener('click', () => {
      draftHour = sAlkmaarTime.value.hour;
      draftMinute = sAlkmaarTime.value.minute;
      showingAddModal = true;
      renderModal();
    });
    headerSlot.append(header);
  };

  const renderAlarms = (): void => {
    const alarms = sAlarms.value;
    contentSlot.innerHTML = `
      <div class="clock-inner">
        <h1 class="clock-large-title">Alarms</h1>
        <div class="clock-schedule-row">
          <span class="clock-bed-icon">${ICONS.bed}</span>
          <span>Jeremy's Schedule · Alkmaar, NL</span>
        </div>
        <div class="clock-alarm-list">
          ${alarms
            .map(
              (a) => `
                <div class="clock-alarm-row${a.enabled ? '' : ' is-off'}">
                  <div class="clock-alarm-info">
                    <div class="clock-alarm-time">${formatHm(a.hour, a.minute)}</div>
                    <div class="clock-alarm-label">${escapeHtml(a.label)}, ${escapeHtml(a.repeatLabel)}</div>
                  </div>
                  <label class="ios-switch" aria-label="Toggle ${escapeHtml(a.label)}">
                    <input type="checkbox" data-toggle-alarm="${a.id}" ${a.enabled ? 'checked' : ''} />
                    <span class="ios-switch-track"></span>
                  </label>
                </div>
              `,
            )
            .join('')}
        </div>
      </div>
    `;
  };

  const renderTimers = (): void => {
    const active = timerRunning || timerPaused || timerFinished;
    const progress =
      totalSeconds > 0 ? Math.max(0, Math.min(1, remainingSeconds / totalSeconds)) : 0;
    const r = 108;
    const circ = 2 * Math.PI * r;
    const dashOffset = circ * (1 - progress);

    contentSlot.innerHTML = `
      <div class="clock-inner clock-timers-inner">
        ${
          !active
            ? `
              <div class="timer-pickers">
                <label class="timer-picker-col">
                  <select class="timer-select" data-pick="h" aria-label="Hours">${buildOptions(23, pickedH, false)}</select>
                  <span class="timer-unit">hr</span>
                </label>
                <label class="timer-picker-col">
                  <select class="timer-select" data-pick="m" aria-label="Minutes">${buildOptions(59, pickedM, false)}</select>
                  <span class="timer-unit">min</span>
                </label>
                <label class="timer-picker-col">
                  <select class="timer-select" data-pick="s" aria-label="Seconds">${buildOptions(59, pickedS, false)}</select>
                  <span class="timer-unit">sec</span>
                </label>
              </div>
              <div class="timer-presets">
                <button type="button" class="timer-preset-pill" data-preset="10">10 sec</button>
                <button type="button" class="timer-preset-pill" data-preset="60">1 min</button>
                <button type="button" class="timer-preset-pill" data-preset="300">5 min</button>
              </div>
            `
            : `
              <div class="timer-ring-wrap">
                <svg class="timer-ring-svg" viewBox="0 0 240 240" aria-hidden="true">
                  <circle cx="120" cy="120" r="${r}" fill="none" stroke="#242426" stroke-width="6"/>
                  <circle cx="120" cy="120" r="${r}" fill="none"
                    stroke="${timerFinished ? '#30D158' : '#FF9F0A'}"
                    stroke-width="6"
                    stroke-linecap="round"
                    stroke-dasharray="${circ.toFixed(2)}"
                    stroke-dashoffset="${dashOffset.toFixed(2)}"
                    transform="rotate(-90 120 120)"
                  />
                </svg>
                <div class="timer-ring-center">
                  <div class="timer-readout">${timerFinished ? 'Done' : formatDuration(remainingSeconds)}</div>
                  <div class="timer-end-row">
                    <span class="timer-bell-icon">${timerFinished ? ICONS.bellSlash : ICONS.bell}</span>
                    <span>${timerFinished ? 'Silent timer complete' : formatAlkmaarOffsetHm(remainingSeconds)}</span>
                  </div>
                </div>
              </div>
            `
        }

        <div class="timer-controls">
          <button type="button" class="timer-circle-btn timer-circle-btn--cancel${active ? '' : ' is-disabled'}" data-timer-action="cancel" ${active ? '' : 'disabled'}>
            ${timerFinished ? 'Reset' : 'Cancel'}
          </button>
          ${
            !active
              ? `<button type="button" class="timer-circle-btn timer-circle-btn--start" data-timer-action="start">Start</button>`
              : timerFinished
                ? `<button type="button" class="timer-circle-btn timer-circle-btn--start" data-timer-action="again">Again</button>`
                : `<button type="button" class="timer-circle-btn ${timerPaused ? 'timer-circle-btn--start' : 'timer-circle-btn--pause'}" data-timer-action="pause">${timerPaused ? 'Resume' : 'Pause'}</button>`
          }
        </div>

        <div class="timer-sound-row">
          <span>When Timer Ends</span>
          <span class="timer-sound-val">
            <span class="timer-bell-icon">${ICONS.bellSlash}</span>
            <span>Silent (Web)</span>
          </span>
        </div>
      </div>
    `;
  };

  const renderContent = (): void => {
    if (tab === 'alarms') renderAlarms();
    else renderTimers();
  };

  const renderTabBar = (): void => {
    tabBar.innerHTML = `
      <button type="button" class="clock-tab-btn${tab === 'alarms' ? ' is-active' : ''}" data-clock-tab="alarms">
        <span class="clock-tab-icon">${ICONS.alarm}</span>
        <span>Alarms</span>
      </button>
      <button type="button" class="clock-tab-btn${tab === 'timers' ? ' is-active' : ''}" data-clock-tab="timers">
        <span class="clock-tab-icon">${ICONS.timer}</span>
        <span>Timers</span>
      </button>
    `;
  };

  const renderModal = (): void => {
    if (!showingAddModal) {
      modalSlot.innerHTML = '';
      return;
    }
    modalSlot.innerHTML = `
      <div class="clock-modal-backdrop" data-modal-close>
        <div class="clock-modal" role="dialog" aria-modal="true" aria-label="Add Alarm">
          <div class="clock-modal-head">
            <button type="button" class="clock-modal-btn" data-modal-cancel>Cancel</button>
            <span class="clock-modal-title">Add Alarm</span>
            <button type="button" class="clock-modal-btn clock-modal-btn--save" data-modal-save>Save</button>
          </div>
          <div class="clock-modal-pickers">
            <label class="timer-picker-col">
              <select class="timer-select" data-draft="h" aria-label="Alarm hour">${buildOptions(23, draftHour, true)}</select>
              <span class="timer-unit">h</span>
            </label>
            <span class="clock-modal-colon">:</span>
            <label class="timer-picker-col">
              <select class="timer-select" data-draft="m" aria-label="Alarm minute">${buildOptions(59, draftMinute, true)}</select>
              <span class="timer-unit">m</span>
            </label>
          </div>
          <input type="text" class="clock-modal-input" data-draft-label placeholder="Label (e.g. Coffee break)" aria-label="Alarm label" />
        </div>
      </div>
    `;
  };

  contentSlot.addEventListener('change', (e) => {
    const target = e.target as HTMLInputElement | HTMLSelectElement;
    if (target.dataset.toggleAlarm) {
      const id = target.dataset.toggleAlarm;
      const checked = (target as HTMLInputElement).checked;
      sAlarms.value = sAlarms.value.map((a) =>
        a.id === id ? { ...a, enabled: checked } : a,
      );
      return;
    }
    if (target.dataset.pick === 'h') pickedH = Number(target.value);
    if (target.dataset.pick === 'm') pickedM = Number(target.value);
    if (target.dataset.pick === 's') pickedS = Number(target.value);
  });

  contentSlot.addEventListener('click', (e) => {
    const target = e.target as HTMLElement;
    const preset = target.closest<HTMLElement>('[data-preset]');
    if (preset?.dataset.preset) {
      startTimer(Number(preset.dataset.preset));
      return;
    }
    const action = target.closest<HTMLElement>('[data-timer-action]')?.dataset
      .timerAction;
    if (action === 'start') startTimer();
    else if (action === 'again') startTimer(totalSeconds);
    else if (action === 'pause') togglePause();
    else if (action === 'cancel') cancelTimer();
  });

  tabBar.addEventListener('click', (e) => {
    const btn = (e.target as HTMLElement).closest<HTMLElement>(
      '[data-clock-tab]',
    );
    if (!btn?.dataset.clockTab) return;
    tab = btn.dataset.clockTab as ClockTab;
    renderHeader();
    renderContent();
    renderTabBar();
  });

  modalSlot.addEventListener('click', (e) => {
    const target = e.target as HTMLElement;
    if (
      target.dataset.modalClose !== undefined ||
      target.closest('[data-modal-cancel]')
    ) {
      showingAddModal = false;
      renderModal();
      return;
    }
    if (target.closest('[data-modal-save]')) {
      const hSel = modalSlot.querySelector<HTMLSelectElement>('[data-draft="h"]');
      const mSel = modalSlot.querySelector<HTMLSelectElement>('[data-draft="m"]');
      const lblInput =
        modalSlot.querySelector<HTMLInputElement>('[data-draft-label]');
      const created: ClockAlarm = {
        id: `alarm_${Date.now()}`,
        hour: Number(hSel?.value ?? draftHour),
        minute: Number(mSel?.value ?? draftMinute),
        label: lblInput?.value.trim() || 'Alarm',
        repeatLabel: 'Custom',
        enabled: true,
      };
      const next = [...sAlarms.value, created].sort(
        (a, b) => a.hour * 60 + a.minute - (b.hour * 60 + b.minute),
      );
      sAlarms.value = next;
      trackEvent('clock_add_alarm');
      showingAddModal = false;
      renderModal();
    }
  });

  const unsubAlarms = sAlarms.subscribe(() => {
    if (tab === 'alarms') renderAlarms();
  });

  renderHeader();
  renderContent();
  renderTabBar();

  wrap.append(headerSlot, contentSlot, tabBar, modalSlot);
  root.append(wrap);

  return () => {
    stopTicker();
    unsubAlarms();
  };
}
