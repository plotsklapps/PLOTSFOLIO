import { sActiveApp, sIsLocked, type ActiveApp } from './store';

interface RouteMeta {
  path: string;
  app: ActiveApp;
  locked: boolean;
  title: string;
  description: string;
}

const BASE_URL = 'https://plotsklapps.dev';

const ROUTES: readonly RouteMeta[] = [
  {
    path: '/',
    app: 'none',
    locked: true,
    title:
      'Jeremy Huchshorn (plotsklapps) — Flutter & Dart Developer | GYMPLY, TRDLTOOL & TODAILY',
    description:
      'Interactive developer portfolio of Jeremy Huchshorn (plotsklapps) from Alkmaar, The Netherlands. Explore an interactive iPhone Air & iPad mini showcasing GYMPLY, TRDLTOOL, TODAILY, live Alkmaar weather, and X posts.',
  },
  {
    path: '/home',
    app: 'none',
    locked: false,
    title: 'Jeremy Huchshorn (plotsklapps) — Interactive Portfolio Home',
    description:
      'Home Screen of Jeremy Huchshorn (plotsklapps) — indie Flutter & Dart developer from Alkmaar, NL. Explore About, Projects, AMS Clock, Alkmaar Weather, and Photos.',
  },
  {
    path: '/about',
    app: 'about',
    locked: false,
    title: 'About Jeremy Huchshorn (plotsklapps) — Flutter & Dart Developer',
    description:
      'About Jeremy Huchshorn (plotsklapps), indie Flutter & Dart developer and app maker based in Alkmaar, The Netherlands.',
  },
  {
    path: '/projects',
    app: 'projects',
    locked: false,
    title: 'Projects — GYMPLY, TRDLTOOL, TODAILY & PLOTSKLAPPS | Jeremy Huchshorn',
    description:
      'Explore apps built by Jeremy Huchshorn (plotsklapps): GYMPLY workout tracker, TRDLTOOL utility app, TODAILY daily tasks & habits, and PLOTSKLAPPS.',
  },
  {
    path: '/photos',
    app: 'photos',
    locked: false,
    title: 'Photos (@plotsklapps X Feed Gallery) — Jeremy Huchshorn',
    description:
      'Apple Photos-style gallery of @plotsklapps posts and updates from Jeremy Huchshorn, synced live from X.',
  },
  {
    path: '/messages',
    app: 'messages',
    locked: false,
    title: 'Contact Jeremy Huchshorn (plotsklapps) — Messages',
    description:
      'Get in touch with Jeremy Huchshorn (plotsklapps) via email (hello@plotsklapps.dev), X (@plotsklapps), or GitHub.',
  },
  {
    path: '/clock',
    app: 'clock',
    locked: false,
    title: 'Alkmaar Clock, Alarms & Timer — Jeremy Huchshorn (plotsklapps)',
    description:
      'Live Europe/Amsterdam clock, Jeremy Huchshorn daily schedule alarms (GYMPLY, TRDLTOOL, TODAILY), and silent countdown timer.',
  },
  {
    path: '/weather',
    app: 'weather',
    locked: false,
    title: 'Live Alkmaar Weather — Jeremy Huchshorn (plotsklapps)',
    description:
      'Live local weather in Alkmaar, North Holland, The Netherlands inside Jeremy Huchshorn’s portfolio.',
  },
  {
    path: '/notes',
    app: 'notes',
    locked: false,
    title: 'Developer Notes — Jeremy Huchshorn (plotsklapps)',
    description:
      'Interactive Apple Notes app with Jeremy Huchshorn’s developer notes, tech stack, and current builds.',
  },
  {
    path: '/calculator',
    app: 'calculator',
    locked: false,
    title: 'Calculator — Jeremy Huchshorn (plotsklapps)',
    description:
      'Interactive dark-mode iOS Calculator inside Jeremy Huchshorn’s portfolio.',
  },
];

const APP_TO_PATH: Record<ActiveApp, string> = {
  none: '/',
  about: '/about',
  projects: '/projects',
  photos: '/photos',
  messages: '/messages',
  clock: '/clock',
  weather: '/weather',
  notes: '/notes',
  calculator: '/calculator',
};

function normalizePath(pathname: string): string {
  const cleaned = pathname.replace(/\/+$/, '').toLowerCase();
  return cleaned === '' ? '/' : cleaned;
}

function findRouteByPath(pathname: string): RouteMeta {
  const norm = normalizePath(pathname);
  return ROUTES.find((r) => r.path === norm) ?? ROUTES[0];
}

function updateDocumentHead(meta: RouteMeta): void {
  document.title = meta.title;

  const descEl = document.querySelector<HTMLMetaElement>(
    'meta[name="description"]',
  );
  if (descEl) descEl.content = meta.description;

  const canonicalEl = document.querySelector<HTMLLinkElement>(
    'link[rel="canonical"]',
  );
  if (canonicalEl) {
    canonicalEl.href =
      meta.path === '/' || meta.path === '/home'
        ? `${BASE_URL}/`
        : `${BASE_URL}${meta.path}`;
  }
}

let applyingFromHistory = false;

/**
 * Initializes deep-link routing so visitors, search crawlers, and shared links
 * like `/projects`, `/about`, `/photos`, and `/messages` open straight into
 * that screen and work seamlessly with browser Back/Forward navigation.
 */
export function startRouter(): void {
  const applyUrl = (pathname: string): void => {
    applyingFromHistory = true;
    const route = findRouteByPath(pathname);
    sIsLocked.value = route.locked;
    sActiveApp.value = route.app;
    updateDocumentHead(route);
    applyingFromHistory = false;
  };

  // Apply initial URL on load (e.g., landing directly on /projects or /about).
  applyUrl(window.location.pathname);

  // Sync URL & metadata whenever user navigates inside the simulated device.
  const syncUrlFromState = (): void => {
    if (applyingFromHistory) return;
    const locked = sIsLocked.value;
    const app = sActiveApp.value;
    const targetPath = locked ? '/' : APP_TO_PATH[app];
    const meta =
      !locked && app === 'none'
        ? ROUTES[0]
        : findRouteByPath(targetPath);

    updateDocumentHead(meta);

    if (normalizePath(window.location.pathname) !== targetPath) {
      window.history.pushState({ app, locked }, '', targetPath);
    }
  };

  sActiveApp.subscribe(syncUrlFromState);
  sIsLocked.subscribe(syncUrlFromState);

  window.addEventListener('popstate', () => {
    applyUrl(window.location.pathname);
  });
}
