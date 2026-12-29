import { sActiveApp, sFormFactor, sIsLocked, type ActiveApp } from './store';

declare global {
  interface Window {
    __phTrackPage?: (path: string, title: string, propsJson?: string) => void;
    __phTrackEvent?: (eventName: string, propsJson?: string) => void;
  }
}

let activeScreenPath: string | null = null;
let enteredAtMs = Date.now();
let started = false;

function currentDeviceLabel(): string {
  return sFormFactor.value === 'ipadMini8' ? 'ipad_mini_8' : 'iphone_air';
}

function describeScreen(
  locked: boolean,
  app: ActiveApp,
): { path: string; title: string } {
  if (locked) return { path: '/lockscreen', title: 'Lock Screen' };
  switch (app) {
    case 'none':
      return { path: '/home', title: 'Home Screen' };
    case 'about':
      return { path: '/about', title: 'About Jeremy' };
    case 'projects':
      return { path: '/projects', title: 'Projects' };
    case 'weather':
      return { path: '/weather', title: 'Alkmaar Weather' };
    case 'clock':
      return { path: '/clock', title: 'Clock & Alarms' };
    case 'notes':
      return { path: '/notes', title: 'Notes' };
    case 'messages':
      return { path: '/messages', title: 'Messages' };
    case 'calculator':
      return { path: '/calculator', title: 'Calculator' };
    case 'photos':
      return { path: '/photos', title: 'Photos' };
  }
}

export function trackEvent(
  eventName: string,
  props: Record<string, string | number | boolean> = {},
): void {
  try {
    window.__phTrackEvent?.(
      eventName,
      JSON.stringify({
        device: currentDeviceLabel(),
        ...props,
      }),
    );
  } catch {
    // Ad-blocker safe no-op.
  }
}

export function openExternalLink(url: string): void {
  trackEvent('external_link_click', { url });
  window.open(url, '_blank', 'noopener,noreferrer');
}

function reportScreenChange(): void {
  const locked = sIsLocked.value;
  const app = sActiveApp.value;
  const { path, title } = describeScreen(locked, app);

  if (path === activeScreenPath) return;

  const now = Date.now();
  if (activeScreenPath !== null) {
    const durationSeconds = Math.max(0, Math.round((now - enteredAtMs) / 1000));
    if (durationSeconds > 0) {
      trackEvent('screen_duration', {
        screen: activeScreenPath,
        duration_seconds: durationSeconds,
      });
    }
  }

  activeScreenPath = path;
  enteredAtMs = now;

  try {
    window.__phTrackPage?.(
      path,
      title,
      JSON.stringify({ device: currentDeviceLabel() }),
    );
  } catch {
    // Ad-blocker safe no-op.
  }

  if (!locked && app !== 'none') {
    trackEvent('open_app', { app });
  }
}

export function startAnalytics(): void {
  if (started) return;
  started = true;
  reportScreenChange();
  sIsLocked.subscribe(() => reportScreenChange());
  sActiveApp.subscribe(() => reportScreenChange());
}
