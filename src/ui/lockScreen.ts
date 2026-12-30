import { sAlkmaarTime } from '../state/alkmaarTime';
import { trackEvent } from '../state/analytics';
import { sFormFactor, sIsLocked } from '../state/store';
import { ICONS } from './icons';
import { renderGlassClockSvg } from './lockClock';

/**
 * Hardware-accelerated iOS 26 / iPadOS 26 Lock Screen with zero-jank GPU
 * pointer swipe-up, mouse-wheel unlock, tap unlock, live Alkmaar clock,
 * owner notifications, and toggleable Liquid Glass flashlight.
 */
export function mountLockScreen(container: HTMLElement): void {
  let flashlightOn = false;
  let dragging = false;
  let startY = 0;
  let currentOffsetY = 0;
  let lastY = 0;
  let lastTs = 0;
  let velocityY = 0;
  let pointerId: number | null = null;
  let lastClockKey = '';

  container.innerHTML = `
    <div class="lock-inner" data-lock-inner>
      <div class="lock-top">
        <div class="lock-date" data-lock-date></div>
        <div class="lock-clock-wrap" data-lock-clock></div>
        <div class="liquid-glass lock-owner-pill">
          <span class="lock-owner-brand" aria-hidden="true">
            <img src="/brand/logo-horizontal.png" alt="" />
          </span>
          <span class="lock-owner-dot" aria-hidden="true">·</span>
          <span class="lock-owner-text" data-lock-owner></span>
        </div>
      </div>

      <div class="lock-spacer"></div>

      <div class="lock-notifications">
        <button type="button" class="liquid-glass lock-notif" data-unlock="notification">
          <span class="lock-notif-icon lock-notif-icon--brand">
            <img src="/brand/icon-p.png" alt="plotsklapps icon" width="24" height="24" />
          </span>
          <span class="lock-notif-body">
            <span class="lock-notif-head">
              <span class="lock-notif-app">PLOTSKLAPPS PORTFOLIO</span>
              <span class="lock-notif-time">now</span>
            </span>
            <span class="lock-notif-title">Jeremy Huchshorn</span>
            <span class="lock-notif-text" data-lock-welcome></span>
          </span>
        </button>

        <button type="button" class="liquid-glass lock-notif" data-unlock="notification">
          <span class="lock-notif-icon lock-notif-icon--green">${ICONS.chatBubble}</span>
          <span class="lock-notif-body">
            <span class="lock-notif-head">
              <span class="lock-notif-app">MESSAGES</span>
              <span class="lock-notif-time">Alkmaar, NL</span>
            </span>
            <span class="lock-notif-title">Say hi or check out my apps</span>
            <span class="lock-notif-text">Live Alkmaar weather, AMS clock, Projects (GYMPLY, TRDLTOOL, TODAILY) &amp; more inside.</span>
          </span>
        </button>
      </div>

      <div class="lock-bottom">
        <button type="button" class="lock-circle-btn lock-circle-btn--flash" data-action="flashlight" aria-label="Toggle flashlight" aria-pressed="false">
          <span class="lock-circle-glyph" data-flash-glyph>${ICONS.flashlightOff}</span>
        </button>

        <button type="button" class="lock-unlock-cue" data-unlock="tap">
          <span class="lock-chevron">${ICONS.chevronUp}</span>
          <span class="lock-hint">Swipe up or tap to unlock</span>
          <span class="lock-home-bar"></span>
        </button>

        <div class="lock-circle-btn lock-circle-btn--camera" aria-hidden="true">
          <span class="lock-circle-glyph">${ICONS.camera}</span>
        </div>
      </div>
    </div>
  `;

  const innerEl = container.querySelector<HTMLElement>('[data-lock-inner]')!;
  const dateEl = container.querySelector<HTMLElement>('[data-lock-date]')!;
  const clockEl = container.querySelector<HTMLElement>('[data-lock-clock]')!;
  const ownerEl = container.querySelector<HTMLElement>('[data-lock-owner]')!;
  const welcomeEl = container.querySelector<HTMLElement>('[data-lock-welcome]')!;
  const flashBtn = container.querySelector<HTMLButtonElement>(
    '[data-action="flashlight"]',
  )!;
  const flashGlyph = container.querySelector<HTMLElement>('[data-flash-glyph]')!;

  const applyDragTransform = (offsetY: number, animate: boolean): void => {
    const progress = Math.max(0, Math.min(1, -offsetY / 220));
    innerEl.style.transition = animate
      ? 'transform 420ms cubic-bezier(0.22, 1, 0.36, 1), opacity 320ms ease-out'
      : 'none';
    innerEl.style.transform = `translate3d(0, ${offsetY}px, 0)`;
    innerEl.style.opacity = String(Math.max(0.4, 1 - progress * 0.45));
  };

  const resetDrag = (animate = false): void => {
    dragging = false;
    pointerId = null;
    currentOffsetY = 0;
    velocityY = 0;
    applyDragTransform(0, animate);
  };

  const unlock = (method: 'swipe' | 'scroll' | 'tap' | 'notification'): void => {
    if (!sIsLocked.value) return;
    trackEvent('device_unlock', { method });
    dragging = false;
    pointerId = null;
    sIsLocked.value = false;
  };

  const syncTimeAndDevice = (): void => {
    const now = sAlkmaarTime.value;
    const isIpad = sFormFactor.value === 'ipadMini8';
    const deviceLabel = isIpad ? 'iPad mini' : 'iPhone Air';

    dateEl.textContent = now.shortDate;
    ownerEl.textContent = `Jeremy's ${deviceLabel} · Alkmaar, NL`;
    welcomeEl.textContent = `You're peeking into my ${deviceLabel}. Swipe up or tap to explore my portfolio.`;

    const key = `${now.hour}:${now.minute}`;
    if (key !== lastClockKey) {
      lastClockKey = key;
      clockEl.innerHTML = renderGlassClockSvg(now.hour, now.minute);
    }
  };

  // Click handlers (flashlight, notifications, tap-to-unlock).
  container.addEventListener('click', (e) => {
    const target = e.target as HTMLElement;
    const flash = target.closest('[data-action="flashlight"]');
    if (flash) {
      e.stopPropagation();
      flashlightOn = !flashlightOn;
      flashBtn.classList.toggle('is-active', flashlightOn);
      flashBtn.setAttribute('aria-pressed', String(flashlightOn));
      flashGlyph.innerHTML = flashlightOn
        ? ICONS.flashlightOn
        : ICONS.flashlightOff;
      trackEvent('flashlight_toggle', { on: flashlightOn });
      return;
    }

    const unlockTrigger = target.closest<HTMLElement>('[data-unlock]');
    if (unlockTrigger) {
      const method =
        unlockTrigger.dataset.unlock === 'notification' ? 'notification' : 'tap';
      unlock(method);
    }
  });

  // Multi-pointer drag (touch finger, mouse, pen/Apple Pencil).
  container.addEventListener('pointerdown', (e) => {
    if (!sIsLocked.value) return;
    if ((e.target as HTMLElement).closest('[data-action="flashlight"]')) return;
    if (e.button !== 0 && e.pointerType === 'mouse') return;

    dragging = true;
    pointerId = e.pointerId;
    startY = e.clientY;
    lastY = e.clientY;
    lastTs = performance.now();
    velocityY = 0;
    currentOffsetY = 0;
    innerEl.style.transition = 'none';
  });

  container.addEventListener('pointermove', (e) => {
    if (!dragging || e.pointerId !== pointerId) return;
    const dy = e.clientY - startY;
    // Engage capture only once user clearly drags vertically so taps still fire cleanly.
    if (Math.abs(dy) > 6 && !container.hasPointerCapture(e.pointerId)) {
      try {
        container.setPointerCapture(e.pointerId);
      } catch {
        // Ignore capture errors on synthetic events.
      }
    }

    const nowTs = performance.now();
    const dt = Math.max(1, nowTs - lastTs);
    velocityY = ((e.clientY - lastY) / dt) * 1000; // px/s
    lastY = e.clientY;
    lastTs = nowTs;

    currentOffsetY = Math.max(-240, Math.min(24, dy));
    applyDragTransform(currentOffsetY, false);
  });

  const finishDrag = (e: PointerEvent): void => {
    if (!dragging || e.pointerId !== pointerId) return;
    if (container.hasPointerCapture(e.pointerId)) {
      try {
        container.releasePointerCapture(e.pointerId);
      } catch {
        // Ignore.
      }
    }
    if (currentOffsetY < -80 || velocityY < -280) {
      unlock('swipe');
    } else {
      resetDrag(true);
    }
  };

  container.addEventListener('pointerup', finishDrag);
  container.addEventListener('pointercancel', finishDrag);

  // Two-finger trackpad / mouse-wheel swipe unlock.
  let wheelAccum = 0;
  let wheelResetTimer: number | null = null;
  container.addEventListener(
    'wheel',
    (e) => {
      if (!sIsLocked.value) return;
      wheelAccum += Math.abs(e.deltaY);
      if (wheelResetTimer !== null) window.clearTimeout(wheelResetTimer);
      if (wheelAccum > 42) {
        wheelAccum = 0;
        unlock('scroll');
      } else {
        wheelResetTimer = window.setTimeout(() => {
          wheelAccum = 0;
        }, 160);
      }
    },
    { passive: true },
  );

  // Always reset drag offset cleanly when re-locking via Dynamic Island / Lock pill.
  sIsLocked.subscribe((locked) => {
    if (locked) {
      resetDrag(false);
    }
  });

  syncTimeAndDevice();
  sAlkmaarTime.subscribe(syncTimeAndDevice);
  sFormFactor.subscribe(syncTimeAndDevice);
}
