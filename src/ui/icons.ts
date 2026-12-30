import type { WeatherIconKind } from '../state/alkmaarWeather';

/**
 * Crisp inline SVG SF-Symbol-inspired glyphs and authentic Apple squircle app
 * icons — zero external icon fonts to download, zero flash of missing glyphs.
 */

export const ICONS = {
  lock: `<svg viewBox="0 0 20 20" fill="currentColor" aria-hidden="true"><path d="M6.5 8.5V6.2a3.5 3.5 0 1 1 7 0v2.3h.8A1.7 1.7 0 0 1 16 10.2v6.1a1.7 1.7 0 0 1-1.7 1.7H5.7A1.7 1.7 0 0 1 4 16.3v-6.1a1.7 1.7 0 0 1 1.7-1.7h.8Zm1.6 0h3.8V6.2a1.9 1.9 0 1 0-3.8 0v2.3Z"/></svg>`,
  locationArrow: `<svg viewBox="0 0 16 16" fill="currentColor" aria-hidden="true"><path d="M14.2 1.8 1.4 7.1c-.6.2-.5 1.1.1 1.2l5.2 1 1 5.2c.1.6 1 .7 1.2.1L14.2 1.8Z"/></svg>`,
  wifi: `<svg viewBox="0 0 20 16" fill="currentColor" aria-hidden="true"><path d="M10 12.2a1.7 1.7 0 1 1 0 3.4 1.7 1.7 0 0 1 0-3.4Zm-4.2-2.5a6.2 6.2 0 0 1 8.4 0 .95.95 0 0 1-1.3 1.4 4.3 4.3 0 0 0-5.8 0 .95.95 0 1 1-1.3-1.4Zm-3-3a10.4 10.4 0 0 1 14.4 0 .95.95 0 0 1-1.35 1.35 8.5 8.5 0 0 0-11.7 0A.95.95 0 1 1 2.8 6.7ZM.3 3.8a14 14 0 0 1 19.4 0 .95.95 0 0 1-1.35 1.35 12.1 12.1 0 0 0-16.7 0A.95.95 0 0 1 .3 3.8Z"/></svg>`,
  signal: `<svg viewBox="0 0 18 13" fill="currentColor" aria-hidden="true"><rect x="0.5" y="9" width="2.8" height="3.5" rx="0.9"/><rect x="4.8" y="6.5" width="2.8" height="6" rx="0.9"/><rect x="9.1" y="3.8" width="2.8" height="8.7" rx="0.9"/><rect x="13.4" y="1" width="2.8" height="11.5" rx="0.9" opacity="0.35"/></svg>`,
  chevronUp: `<svg viewBox="0 0 20 12" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 9.5 10 2.5l7 7"/></svg>`,
  chevronLeft: `<svg viewBox="0 0 14 22" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M11 2 2.5 11 11 20"/></svg>`,
  camera: `<svg viewBox="0 0 24 20" fill="currentColor" aria-hidden="true"><path d="M8.5 2a2 2 0 0 0-1.6.8L5.6 4.5H3.5A2.5 2.5 0 0 0 1 7v9.5A2.5 2.5 0 0 0 3.5 19h17a2.5 2.5 0 0 0 2.5-2.5V7a2.5 2.5 0 0 0-2.5-2.5h-2.1l-1.3-1.7A2 2 0 0 0 15.5 2h-7Zm3.5 4.8a4.8 4.8 0 1 1 0 9.6 4.8 4.8 0 0 1 0-9.6Zm0 1.8a3 3 0 1 0 0 6 3 3 0 0 0 0-6Z"/></svg>`,
  flashlightOff: `<svg viewBox="0 0 24 28" fill="currentColor" aria-hidden="true"><path d="M7.5 3h9v3.2c0 .6-.2 1.2-.6 1.7L14.5 9.6V23a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2V9.6L8.1 7.9A2.6 2.6 0 0 1 7.5 6.2V3Zm4.5 10.5a1.2 1.2 0 0 0-1.2 1.2v2.1a1.2 1.2 0 1 0 2.4 0v-2.1a1.2 1.2 0 0 0-1.2-1.2Z"/></svg>`,
  flashlightOn: `<svg viewBox="0 0 24 28" fill="currentColor" aria-hidden="true"><path d="M6.8 1.2 8.2 3.8M12 .4v3M17.2 1.2l-1.4 2.6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><path d="M7.5 5.4h9v2.8c0 .6-.2 1.2-.6 1.7l-1.4 1.7V24a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2V11.6L8.1 9.9a2.6 2.6 0 0 1-.6-1.7V5.4Zm4.5 9.4a1.2 1.2 0 0 0-1.2 1.2v2.1a1.2 1.2 0 1 0 2.4 0V16a1.2 1.2 0 0 0-1.2-1.2Z"/></svg>`,
  sparkles: `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 2l2.2 6.6L21 11l-6.8 2.4L12 20l-2.2-6.6L3 11l6.8-2.4L12 2Zm7 14 1.1 3.1L23 20l-2.9.9L19 24l-1.1-3.1L15 20l2.9-.9L19 16Z"/></svg>`,
  chatBubble: `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 3C6.5 3 2 6.8 2 11.4c0 2.3 1.1 4.4 3 5.9-.2 1.4-.9 2.7-1.7 3.4-.2.2-.1.6.2.6 1.8.1 3.8-.6 5.1-1.5 1.1.3 2.2.5 3.4.5 5.5 0 10-3.8 10-8.9S17.5 3 12 3Z"/></svg>`,
  plus: `<svg viewBox="0 0 22 22" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" aria-hidden="true"><path d="M11 3v16M3 11h16"/></svg>`,
  refresh: `<svg viewBox="0 0 22 22" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M18.2 11a7.2 7.2 0 1 1-2-5M18.2 3.8v3.6h-3.6"/></svg>`,
  external: `<svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M11 3h6v6M17 3l-8 8M15 11.5V15a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2h3.5"/></svg>`,
  compose: `<svg viewBox="0 0 22 22" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M13 3.5H5.5a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h11a2 2 0 0 0 2-2V9"/><path d="M16.8 2.8a1.9 1.9 0 0 1 2.7 2.7L11 14l-3.4.8.8-3.4 8.4-8.6Z"/></svg>`,
  arrowUp: `<svg viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 14.5V3.5M4.5 8 9 3.5 13.5 8"/></svg>`,
  alarm: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="13" r="8"/><path d="M12 9v4l2.8 1.8M5 3 2 6M22 6l-3-3"/></svg>`,
  timer: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="13.5" r="7.5"/><path d="M12 13.5 15.5 10M9.5 3h5M12 3v3"/></svg>`,
  bed: `<svg viewBox="0 0 24 18" fill="currentColor" aria-hidden="true"><path d="M2 3a1 1 0 0 1 2 0v6h16a2 2 0 0 1 2 2v4a1 1 0 1 1-2 0v-1.5H4V15a1 1 0 1 1-2 0V3Zm5.5 4.8A2.2 2.2 0 1 0 7.5 3.4a2.2 2.2 0 0 0 0 4.4ZM11 5.2a1.6 1.6 0 0 1 1.6-1.6h5.8A2.6 2.6 0 0 1 21 6.2V8H11V5.2Z"/></svg>`,
  bell: `<svg viewBox="0 0 20 20" fill="currentColor" aria-hidden="true"><path d="M10 2a5.5 5.5 0 0 0-5.5 5.5v3.2L3 13v1h14v-1l-1.5-2.3V7.5A5.5 5.5 0 0 0 10 2Zm-2 13.5a2 2 0 0 0 4 0H8Z"/></svg>`,
  bellSlash: `<svg viewBox="0 0 20 20" fill="currentColor" aria-hidden="true"><path d="M3.2 2.1 2 3.3l3.1 3.1c-.4.7-.6 1.6-.6 2.5v2L3 13v1h9.7l4 4 1.2-1.2-14.7-14.7ZM10 2a5.5 5.5 0 0 1 5.5 5.5v3.2l1.2 1.8L7.6 3.4A5.4 5.4 0 0 1 10 2Zm-2 13.5a2 2 0 0 0 4 0H8Z"/></svg>`,
  mail: `<svg viewBox="0 0 20 16" fill="currentColor" aria-hidden="true"><path d="M2.5 1A2.5 2.5 0 0 0 0 3.5v9A2.5 2.5 0 0 0 2.5 15h15a2.5 2.5 0 0 0 2.5-2.5v-9A2.5 2.5 0 0 0 17.5 1h-15Zm0 2h15L10 8.5 2.5 3Z"/></svg>`,
  at: `<svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><circle cx="10" cy="10" r="3.4"/><path d="M13.4 10v1.3a2.1 2.1 0 0 0 4.2 0V10a7.6 7.6 0 1 0-3 6.1"/></svg>`,
  code: `<svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6.5 6 2.5 10l4 4M13.5 6l4 4-4 4M11.5 3.5l-3 13"/></svg>`,
  pin: `<svg viewBox="0 0 20 20" fill="currentColor" aria-hidden="true"><path d="M10 1.5A5.5 5.5 0 0 0 4.5 7c0 4 5.5 11.2 5.5 11.2S15.5 11 15.5 7A5.5 5.5 0 0 0 10 1.5Zm0 7.5a2 2 0 1 1 0-4 2 2 0 0 1 0 4Z"/></svg>`,
  radio: `<svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><circle cx="10" cy="10" r="2" fill="currentColor"/><path d="M6.5 6.5a5 5 0 0 0 0 7M13.5 6.5a5 5 0 0 1 0 7M3.8 3.8a8.8 8.8 0 0 0 0 12.4M16.2 3.8a8.8 8.8 0 0 1 0 12.4"/></svg>`,
  stack: `<svg viewBox="0 0 16 16" fill="currentColor" aria-hidden="true"><rect x="4" y="4" width="10" height="10" rx="2"/><path d="M2 10.5V4a2 2 0 0 1 2-2h6.5" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>`,
  quote: `<svg viewBox="0 0 16 16" fill="currentColor" aria-hidden="true"><path d="M3 3h10a2 2 0 0 1 2 2v5.5a2 2 0 0 1-2 2H6.5L3 15v-2.5A2 2 0 0 1 1 10.5V5a2 2 0 0 1 2-2Z"/></svg>`,
  photoFrame: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="16" rx="3"/><circle cx="9" cy="10" r="1.8"/><path d="m21 16-4.8-4.8a1.5 1.5 0 0 0-2.1 0L7 18.3"/></svg>`,
  heart: `<svg viewBox="0 0 18 18" fill="currentColor" aria-hidden="true"><path d="M9 15.8 7.8 14.7C3.7 11 1.2 8.7 1.2 5.9A3.8 3.8 0 0 1 5 2.1c1.3 0 2.5.6 3.3 1.6L9 4.5l.7-.8A4.2 4.2 0 0 1 13 2.1a3.8 3.8 0 0 1 3.8 3.8c0 2.8-2.5 5.1-6.6 8.8L9 15.8Z"/></svg>`,
  repost: `<svg viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M13 2.5 15.5 5 13 7.5M2.5 9V7.5A2.5 2.5 0 0 1 5 5h10.5M5 15.5 2.5 13 5 10.5M15.5 9v1.5A2.5 2.5 0 0 1 13 13H2.5"/></svg>`,
  chevronRight: `<svg viewBox="0 0 14 22" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 2l8.5 9L3 20"/></svg>`,
  apple: `<svg viewBox="0 0 20 24" fill="currentColor" aria-hidden="true"><path d="M15.5 12.6c0-2.5 2-3.7 2.1-3.8-1.2-1.7-3-2-3.6-2-1.5-.2-3 .9-3.8.9-.8 0-2-.9-3.3-.9-1.7 0-3.2 1-4.1 2.5-1.8 3.1-.5 7.6 1.3 10.1.9 1.2 1.9 2.6 3.2 2.5 1.3-.1 1.8-.8 3.3-.8 1.5 0 2 .8 3.3.8 1.4 0 2.3-1.2 3.1-2.5 1-1.4 1.4-2.8 1.4-2.9 0-.1-2.9-1.1-2.9-3.9ZM13 5.1c.7-.9 1.2-2.1 1.1-3.3-1 .1-2.3.7-3 1.6-.6.7-1.2 2-1.1 3.1 1.2.1 2.3-.6 3-1.4Z"/></svg>`,
  playStore: `<svg viewBox="0 0 20 22" fill="currentColor" aria-hidden="true"><path d="M1.6 1.3A1.5 1.5 0 0 0 1 2.5v17c0 .5.2.9.6 1.2l9.4-9.7-9.4-9.7Zm10.7 10.9-2.1 2.2 6.8 3.9c.9.5 1.7-.1 1.7-.8 0-.4-.2-.8-.7-1.1l-5.7-4.2Zm0-2.4 5.7-4.2c.5-.3.7-.7.7-1.1 0-.7-.8-1.3-1.7-.8l-6.8 3.9 2.1 2.2Z"/></svg>`,
  globe: `<svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><circle cx="10" cy="10" r="8"/><path d="M2.4 10h15.2M10 2a12 12 0 0 1 0 16M10 2a12 12 0 0 0 0 16"/></svg>`,
  download: `<svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M10 3v10m0 0-3.8-3.8M10 13l3.8-3.8M3.5 16.5h13"/></svg>`,
  close: `<svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" aria-hidden="true"><path d="m5 5 10 10M15 5 5 15"/></svg>`,
} as const;

export function weatherIconSvg(kind: WeatherIconKind): string {
  switch (kind) {
    case 'sun':
      return `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><circle cx="12" cy="12" r="5"/><path d="M12 2v2.4M12 19.6V22M4.9 4.9l1.7 1.7M17.4 17.4l1.7 1.7M2 12h2.4M19.6 12H22M4.9 19.1l1.7-1.7M17.4 6.6l1.7-1.7" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>`;
    case 'partlyCloudy':
      return `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><circle cx="9.2" cy="8.5" r="3.6" opacity="0.9"/><path d="M7.5 19h10a3.8 3.8 0 0 0 .5-7.6A5.2 5.2 0 0 0 8 10.7a3.6 3.6 0 0 0-.5 8.3Z"/></svg>`;
    case 'cloud':
      return `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M6.8 18.8h10.8a4 4 0 0 0 .5-8 5.6 5.6 0 0 0-10.7-1.2 4.1 4.1 0 0 0-.6 9.2Z"/></svg>`;
    case 'fog':
      return `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M5 10.5a4.5 4.5 0 0 1 8.8-1.4A3.5 3.5 0 0 1 19 12.2H5.5" fill="currentColor" stroke="none"/><path d="M4 15.5h16M6 19h12"/></svg>`;
    case 'rain':
    case 'showers':
      return `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M6.5 14.5h11a3.5 3.5 0 0 0 .4-7A5 5 0 0 0 8.2 6.5a3.7 3.7 0 0 0-1.7 8Z"/><path d="M8.5 17.5 7.5 21M12.5 17.5 11.5 21M16.5 17.5 15.5 21" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>`;
    case 'snow':
      return `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M12 3v18M4.2 7.5l15.6 9M19.8 7.5l-15.6 9"/></svg>`;
    case 'thunder':
      return `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M6.5 14h11a3.5 3.5 0 0 0 .4-7A5 5 0 0 0 8.2 6a3.7 3.7 0 0 0-1.7 8Z"/><path d="m12.8 14.5-3 4.8h2.6l-1.2 3.7 4-5.2h-2.5l1.1-3.3h-1Z"/></svg>`;
    case 'wind':
    default:
      return `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 8.5h10.5a2.5 2.5 0 1 0-2.5-2.5M3 13h14.5a2.5 2.5 0 1 1-2.5 2.5M3 17.5h7.5a2 2 0 1 1-2 2"/></svg>`;
  }
}

/**
 * Handcrafted Apple-style squircle app icons for the Home Screen & Dock.
 */
export const APP_ICONS = {
  x: `<svg viewBox="0 0 60 60" aria-hidden="true">
    <defs>
      <linearGradient id="ic-x-bg" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="#20222A"/>
        <stop offset="100%" stop-color="#050608"/>
      </linearGradient>
    </defs>
    <rect width="60" height="60" rx="14" fill="url(#ic-x-bg)"/>
    <path d="M33.2 27.1 45.6 13h-3l-10.7 12.2L23.4 13H13.5l13 18.6L13.5 47h3l11.3-12.9L36.8 47h9.9L33.2 27.1Zm-4 4.6-1.3-1.9L17.6 15.2h4.5l8.4 11.8 1.3 1.9 10.9 15.3h-4.5l-9-12.5Z" fill="#fff"/>
  </svg>`,

  github: `<svg viewBox="0 0 60 60" aria-hidden="true">
    <defs>
      <linearGradient id="ic-gh-bg" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#353844"/>
        <stop offset="100%" stop-color="#14161D"/>
      </linearGradient>
    </defs>
    <rect width="60" height="60" rx="14" fill="url(#ic-gh-bg)"/>
    <path fill="#fff" fill-rule="evenodd" clip-rule="evenodd" d="M30 12.5c-9.9 0-18 8-18 18 0 8 5.2 14.7 12.3 17.1.9.2 1.2-.4 1.2-.9v-3.2c-5 1.1-6.1-2.1-6.1-2.1-.8-2.1-2-2.6-2-2.6-1.6-1.1.1-1.1.1-1.1 1.8.1 2.8 1.8 2.8 1.8 1.6 2.7 4.2 1.9 5.3 1.5.2-1.2.6-1.9 1.1-2.4-4-.4-8.2-2-8.2-8.9 0-2 .7-3.6 1.8-4.8-.2-.5-.8-2.3.2-4.8 0 0 1.5-.5 4.9 1.8a17 17 0 0 1 9 0c3.4-2.3 4.9-1.8 4.9-1.8 1 2.5.4 4.3.2 4.8 1.1 1.2 1.8 2.8 1.8 4.8 0 6.9-4.2 8.4-8.2 8.9.6.5 1.2 1.6 1.2 3.3v4.8c0 .5.3 1 1.2.9 7.2-2.4 12.3-9.1 12.3-17.1 0-10-8-18-18-18Z"/>
  </svg>`,

  instagram: `<svg viewBox="0 0 60 60" aria-hidden="true">
    <defs>
      <radialGradient id="ic-ig-bg" cx="25%" cy="100%" r="120%">
        <stop offset="0%" stop-color="#FDF497"/>
        <stop offset="10%" stop-color="#FD5949"/>
        <stop offset="50%" stop-color="#D6249F"/>
        <stop offset="92%" stop-color="#285AEB"/>
      </radialGradient>
    </defs>
    <rect width="60" height="60" rx="14" fill="url(#ic-ig-bg)"/>
    <rect x="14" y="14" width="32" height="32" rx="9" fill="none" stroke="#fff" stroke-width="3.2"/>
    <circle cx="30" cy="30" r="7.5" fill="none" stroke="#fff" stroke-width="3.2"/>
    <circle cx="39.2" cy="20.8" r="2.1" fill="#fff"/>
  </svg>`,

  messages: `<svg viewBox="0 0 60 60" aria-hidden="true">
    <defs>
      <linearGradient id="ic-msg-bg" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#5CF37A"/>
        <stop offset="100%" stop-color="#24C84B"/>
      </linearGradient>
    </defs>
    <rect width="60" height="60" rx="14" fill="url(#ic-msg-bg)"/>
    <path d="M30 14.5c-10.3 0-18.5 6.9-18.5 15.3 0 4.6 2.5 8.7 6.4 11.5-.3 2.5-1.5 4.8-3 6-.3.3-.1.9.4.9 3.2.2 6.8-1 9-2.6 1.8.5 3.7.8 5.7.8 10.3 0 18.5-6.9 18.5-15.4S40.3 14.5 30 14.5Z" fill="#fff"/>
  </svg>`,

  notes: `<svg viewBox="0 0 60 60" aria-hidden="true">
    <defs>
      <linearGradient id="ic-note-top" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#FFE047"/>
        <stop offset="100%" stop-color="#F7C200"/>
      </linearGradient>
      <clipPath id="ic-note-clip"><rect width="60" height="60" rx="14"/></clipPath>
    </defs>
    <g clip-path="url(#ic-note-clip)">
      <rect width="60" height="60" fill="#F9F9FB"/>
      <rect width="60" height="19" fill="url(#ic-note-top)"/>
      <line x1="0" y1="19.5" x2="60" y2="19.5" stroke="#D1D1D6" stroke-width="1.2" stroke-dasharray="2.5 2.5"/>
      <line x1="0" y1="31" x2="60" y2="31" stroke="#E5E5EA" stroke-width="1.2"/>
      <line x1="0" y1="42" x2="60" y2="42" stroke="#E5E5EA" stroke-width="1.2"/>
      <line x1="0" y1="53" x2="60" y2="53" stroke="#E5E5EA" stroke-width="1.2"/>
    </g>
  </svg>`,

  calculator: `<svg viewBox="0 0 60 60" aria-hidden="true">
    <defs>
      <linearGradient id="ic-calc-bg" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#2E3036"/>
        <stop offset="100%" stop-color="#17181C"/>
      </linearGradient>
    </defs>
    <rect width="60" height="60" rx="14" fill="url(#ic-calc-bg)"/>
    <rect x="11" y="10" width="38" height="11" rx="3.5" fill="#101114"/>
    <circle cx="16" cy="29" r="4.2" fill="#8E8E93"/>
    <circle cx="29.5" cy="29" r="4.2" fill="#8E8E93"/>
    <circle cx="43.5" cy="29" r="4.2" fill="#FF9F0A"/>
    <circle cx="16" cy="39.5" r="4.2" fill="#505056"/>
    <circle cx="29.5" cy="39.5" r="4.2" fill="#505056"/>
    <circle cx="43.5" cy="39.5" r="4.2" fill="#FF9F0A"/>
    <rect x="11.8" y="46.2" width="22" height="8.2" rx="4.1" fill="#505056"/>
    <circle cx="43.5" cy="50.3" r="4.2" fill="#FF9F0A"/>
  </svg>`,

  photos: `<svg viewBox="0 0 60 60" aria-hidden="true">
    <rect width="60" height="60" rx="14" fill="#FFFFFF"/>
    <g transform="translate(30 30)" opacity="0.88">
      <rect x="-5.5" y="-21" width="11" height="18" rx="5.5" fill="#FF9500" transform="rotate(0)"/>
      <rect x="-5.5" y="-21" width="11" height="18" rx="5.5" fill="#FFCC00" transform="rotate(45)"/>
      <rect x="-5.5" y="-21" width="11" height="18" rx="5.5" fill="#34C759" transform="rotate(90)"/>
      <rect x="-5.5" y="-21" width="11" height="18" rx="5.5" fill="#32ADE6" transform="rotate(135)"/>
      <rect x="-5.5" y="-21" width="11" height="18" rx="5.5" fill="#007AFF" transform="rotate(180)"/>
      <rect x="-5.5" y="-21" width="11" height="18" rx="5.5" fill="#AF52DE" transform="rotate(225)"/>
      <rect x="-5.5" y="-21" width="11" height="18" rx="5.5" fill="#FF2D55" transform="rotate(270)"/>
      <rect x="-5.5" y="-21" width="11" height="18" rx="5.5" fill="#FF3B30" transform="rotate(315)"/>
    </g>
  </svg>`,
} as const;
