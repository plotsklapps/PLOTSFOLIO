/**
 * Native inline SVG recreation of the dark indigo/lavender sculpted glossy wave
 * wallpaper (iOS 26 / iPhone Air), rendered once on the GPU with zero image
 * network requests.
 */
export function createWallpaperSvg(): string {
  return `<svg class="ios-wallpaper-svg" viewBox="0 0 1000 1000" preserveAspectRatio="xMidYMid slice" aria-hidden="true">
    <defs>
      <linearGradient id="wp-base" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#0A0D18"/>
        <stop offset="35%" stop-color="#15192B"/>
        <stop offset="72%" stop-color="#1F233A"/>
        <stop offset="100%" stop-color="#0B0E1A"/>
      </linearGradient>
      <radialGradient id="wp-glow-top" cx="27%" cy="21%" r="55%">
        <stop offset="0%" stop-color="#565E8A" stop-opacity="0.55"/>
        <stop offset="55%" stop-color="#282D4A" stop-opacity="0.25"/>
        <stop offset="100%" stop-color="#000000" stop-opacity="0"/>
      </radialGradient>
      <radialGradient id="wp-glow-right" cx="87%" cy="56%" r="55%">
        <stop offset="0%" stop-color="#7C83B5" stop-opacity="0.42"/>
        <stop offset="55%" stop-color="#343A5E" stop-opacity="0.20"/>
        <stop offset="100%" stop-color="#000000" stop-opacity="0"/>
      </radialGradient>
      <linearGradient id="wp-r1" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="#42486F" stop-opacity="0.78"/>
        <stop offset="52%" stop-color="#171B30" stop-opacity="0.90"/>
        <stop offset="100%" stop-color="#606794" stop-opacity="0.52"/>
      </linearGradient>
      <linearGradient id="wp-r2" x1="1" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#7D85B2" stop-opacity="0.45"/>
        <stop offset="38%" stop-color="#232842" stop-opacity="0.88"/>
        <stop offset="74%" stop-color="#0E1120" stop-opacity="0.95"/>
        <stop offset="100%" stop-color="#4A507B" stop-opacity="0.45"/>
      </linearGradient>
      <linearGradient id="wp-r3" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#394066" stop-opacity="0.58"/>
        <stop offset="55%" stop-color="#141829" stop-opacity="0.94"/>
        <stop offset="100%" stop-color="#0A0D18" stop-opacity="0.98"/>
      </linearGradient>
      <linearGradient id="wp-spec" x1="0" y1="0" x2="1" y2="0">
        <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0"/>
        <stop offset="50%" stop-color="#E6EAFF" stop-opacity="0.45"/>
        <stop offset="100%" stop-color="#FFFFFF" stop-opacity="0"/>
      </linearGradient>
      <filter id="wp-blur" x="-15%" y="-15%" width="130%" height="130%">
        <feGaussianBlur stdDeviation="14"/>
      </filter>
      <radialGradient id="wp-vig" cx="50%" cy="50%" r="72%">
        <stop offset="45%" stop-color="#000000" stop-opacity="0"/>
        <stop offset="100%" stop-color="#04060C" stop-opacity="0.48"/>
      </radialGradient>
    </defs>

    <rect width="1000" height="1000" fill="url(#wp-base)"/>
    <rect width="1000" height="1000" fill="url(#wp-glow-top)"/>
    <rect width="1000" height="1000" fill="url(#wp-glow-right)"/>

    <path d="M-100 80 C 550 -40, 720 300, 220 420 C -150 500, 350 580, 1100 360 L 1100 180 C 650 360, 450 20, -100 -50 Z" fill="url(#wp-r1)"/>
    <path d="M-150 460 C 350 260, 880 300, 1150 540 L 1150 880 C 780 620, 240 640, -150 840 Z" fill="url(#wp-r2)"/>
    <path d="M-100 920 C 180 560, 680 660, 1100 480 L 1100 1050 L -100 1050 Z" fill="url(#wp-r3)"/>

    <g fill="none" stroke-linecap="round">
      <path d="M420 -20 C 680 180, 480 340, 160 400" stroke="#BCC4F2" stroke-opacity="0.22" stroke-width="24" filter="url(#wp-blur)"/>
      <path d="M420 -20 C 680 180, 480 340, 160 400" stroke="url(#wp-spec)" stroke-width="4.5" opacity="0.78"/>

      <path d="M-50 450 C 380 250, 850 340, 1080 540" stroke="#BCC4F2" stroke-opacity="0.26" stroke-width="30" filter="url(#wp-blur)"/>
      <path d="M-50 450 C 380 250, 850 340, 1080 540" stroke="url(#wp-spec)" stroke-width="6" opacity="0.92"/>

      <path d="M-50 880 C 250 560, 720 680, 1080 480" stroke="#BCC4F2" stroke-opacity="0.18" stroke-width="22" filter="url(#wp-blur)"/>
      <path d="M-50 880 C 250 560, 720 680, 1080 480" stroke="url(#wp-spec)" stroke-width="4.5" opacity="0.72"/>
    </g>

    <rect width="1000" height="1000" fill="url(#wp-vig)"/>
  </svg>`;
}
