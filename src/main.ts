import './styles/tokens.css';
import './styles/device.css';
import './styles/lockscreen.css';
import './styles/homescreen.css';
import './styles/apps.css';

import { startAlkmaarClock } from './state/alkmaarTime';
import { fetchAlkmaarWeather } from './state/alkmaarWeather';
import { startAnalytics } from './state/analytics';
import { startBatteryMonitoring } from './state/battery';
import { startRouter } from './state/router';
import { sActiveApp, sFormFactor, sIsLocked } from './state/store';
import { fetchGalleryPosts } from './state/xGallery';
import { mountAboutApp } from './ui/apps/aboutApp';
import { mountAppHost } from './ui/apps/appHost';
import { mountCalculatorApp } from './ui/apps/calculatorApp';
import { mountClockApp } from './ui/apps/clockApp';
import { mountMessagesApp } from './ui/apps/messagesApp';
import { mountNotesApp } from './ui/apps/notesApp';
import { mountPhotosApp } from './ui/apps/photosApp';
import { mountProjectsApp } from './ui/apps/projectsApp';
import { mountWeatherApp } from './ui/apps/weatherApp';
import { mountHomeScreen } from './ui/homeScreen';
import { mountLockScreen } from './ui/lockScreen';
import { mountStatusBar } from './ui/statusBar';
import { createWallpaperSvg } from './ui/wallpaper';

const TABLET_BREAKPOINT = 700;

function computeFormFactor(): 'ipadMini8' | 'iphoneAir' {
  return window.innerWidth >= TABLET_BREAKPOINT ? 'ipadMini8' : 'iphoneAir';
}

/**
 * Scales the physical titanium device frame cleanly inside any viewport
 * while preserving exact iPhone Air (413×872) and landscape iPad mini 8
 * (1153×764) proportions with zero scrollbars.
 */
function updateDeviceScale(frame: HTMLElement): void {
  const isIpad = sFormFactor.value === 'ipadMini8';
  const baseW = isIpad ? 1153 : 413;
  const baseH = isIpad ? 764 : 872;
  const pad = isIpad ? 40 : 16;

  const availW = Math.max(240, window.innerWidth - pad);
  const availH = Math.max(320, window.innerHeight - pad);
  const scale = Math.min(availW / baseW, availH / baseH, 1.04);

  frame.style.setProperty('--device-scale', scale.toFixed(4));
}

function bootstrap(): void {
  const mountRoot = document.getElementById('app');
  if (!mountRoot) return;

  // Replace static SEO fallback smoothly on boot.
  mountRoot.innerHTML = `
    <div class="studio-stage">
      <div class="device-frame" data-device-frame>
        <div class="device-side-btn device-side-btn--left-1" aria-hidden="true"></div>
        <div class="device-side-btn device-side-btn--left-2" aria-hidden="true"></div>
        <div class="device-side-btn device-side-btn--left-3" aria-hidden="true"></div>
        <div class="device-side-btn device-side-btn--right" aria-hidden="true"></div>
        <div class="device-top-btn device-top-btn--1" aria-hidden="true"></div>
        <div class="device-top-btn device-top-btn--2" aria-hidden="true"></div>
        <div class="device-top-btn device-top-btn--power" aria-hidden="true"></div>

        <div class="device-bezel">
          <div class="ipad-camera-dot" aria-hidden="true"></div>
          <div class="device-screen">
            <div class="ios-wallpaper" data-wallpaper>${createWallpaperSvg()}</div>
            <div class="os-layer os-home" data-home-layer></div>
            <div class="os-layer os-lock is-locked" data-lock-layer></div>
            <div class="os-layer os-app-host" data-app-host aria-hidden="true"></div>
            <div class="os-status-bar-wrap" data-status-bar></div>
          </div>
        </div>
      </div>
    </div>
  `;

  const frame = mountRoot.querySelector<HTMLElement>('[data-device-frame]')!;
  const wallpaper = mountRoot.querySelector<HTMLElement>('[data-wallpaper]')!;
  const homeLayer = mountRoot.querySelector<HTMLElement>('[data-home-layer]')!;
  const lockLayer = mountRoot.querySelector<HTMLElement>('[data-lock-layer]')!;
  const appHost = mountRoot.querySelector<HTMLElement>('[data-app-host]')!;
  const statusBar = mountRoot.querySelector<HTMLElement>('[data-status-bar]')!;

  const syncFormFactor = (): void => {
    const next = computeFormFactor();
    sFormFactor.value = next;
    frame.classList.toggle('device-frame--ipad', next === 'ipadMini8');
    frame.classList.toggle('device-frame--iphone', next === 'iphoneAir');
    updateDeviceScale(frame);
  };

  syncFormFactor();
  window.addEventListener('resize', syncFormFactor, { passive: true });

  // Mount live OS layers.
  mountStatusBar(statusBar);
  mountHomeScreen(homeLayer);
  mountLockScreen(lockLayer);
  mountAppHost(appHost, {
    about: mountAboutApp,
    projects: mountProjectsApp,
    weather: mountWeatherApp,
    clock: mountClockApp,
    notes: mountNotesApp,
    messages: mountMessagesApp,
    calculator: mountCalculatorApp,
    photos: mountPhotosApp,
  });

  // Coordinate Lock Screen ↔ Home Screen spring transition cleanly on GPU.
  const syncLockVisual = (locked: boolean): void => {
    lockLayer.classList.toggle('is-locked', locked);
    lockLayer.setAttribute('aria-hidden', String(!locked));
    homeLayer.classList.toggle('is-unlocked', !locked);
    homeLayer.setAttribute('aria-hidden', String(locked));
    wallpaper.classList.toggle('is-dimmed', !locked);
  };
  syncLockVisual(sIsLocked.value);
  sIsLocked.subscribe(syncLockVisual);

  // Dim Home Screen slightly behind open apps.
  sActiveApp.subscribe((app) => {
    homeLayer.classList.toggle('has-open-app', app !== 'none');
  });

  // Start URL router first so deep links (/projects, /about, etc.) unlock
  // directly into the requested app before analytics logs the initial screen.
  startRouter();

  // Start live background services (zero-blocking).
  startAlkmaarClock();
  startAnalytics();
  void fetchAlkmaarWeather();
  void startBatteryMonitoring();
  void fetchGalleryPosts();
}

bootstrap();
