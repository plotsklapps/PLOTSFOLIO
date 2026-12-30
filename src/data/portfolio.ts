export const PORTFOLIO_LINKS = {
  emailAddress: 'plotsklapps@gmail.com',
  x: 'https://x.com/plotsklapps',
  github: 'https://github.com/plotsklapps',
  instagram: 'https://instagram.com/gymply.app',
  gymply: 'https://gymply.org',
  gymplyPwa: 'https://gymply.app',
  gymplyAppStore: 'https://apps.apple.com/app/id6838297970',
  gymplyGooglePlay:
    'https://play.google.com/store/apps/details?id=dev.plotsklapps.gymply',
  gymplyApk:
    'https://github.com/plotsklapps/GYMPLY/releases/latest/download/gymply.apk',
  gymplyRepo: 'https://github.com/plotsklapps/GYMPLY',
} as const;

export interface GymplyShowcase {
  name: string;
  eyebrow: string;
  headline: string;
  pitch: string;
  iconSrc: string;
  highlights: readonly string[];
  screenshots: readonly { src: string; alt: string; caption: string }[];
  platforms: readonly {
    id: 'ios' | 'android' | 'pwa' | 'github';
    alt: string;
    badgeSrc: string;
    url: string;
  }[];
  websiteUrl: string;
  apkUrl: string;
}

export const GYMPLY_SHOWCASE: GymplyShowcase = {
  name: 'GYMPLY.',
  eyebrow: 'FEATURED FLAGSHIP APP',
  headline: '100% Free · 0% Ads · Offline Workout Tracker',
  pitch:
    'Tired of bloated gym apps begging for subscriptions and accounts? ' +
    'Built from scratch in Flutter as my long-term passion project — fast, ' +
    'completely private, and 100% offline with 4,000+ exercises, iOS Live ' +
    'Activities, muscle activation heatmaps, and zero tracking.',
  iconSrc: '/gymply/icon.png',
  highlights: [
    '4,000+ Exercises',
    '100% Offline',
    'iOS Live Activities',
    'Muscle Heatmaps',
    'Open Source',
  ],
  screenshots: [
    {
      src: '/gymply/screen-1.jpg',
      alt: 'GYMPLY workout timer, yearly consistency dots, and muscle activation heatmap',
      caption: 'Timer focused · Muscle heatmap',
    },
    {
      src: '/gymply/screen-2.jpg',
      alt: 'GYMPLY library with 4,000+ offline exercises, muscle filters, and visuals',
      caption: '4,000+ offline exercises',
    },
    {
      src: '/gymply/screen-3.jpg',
      alt: 'GYMPLY big button gym-floor interface for fast weight and rep logging',
      caption: 'Big button gym-floor UI',
    },
  ],
  platforms: [
    {
      id: 'ios',
      alt: 'Download GYMPLY on the App Store',
      badgeSrc: '/gymply/badge-appstore.png',
      url: PORTFOLIO_LINKS.gymplyAppStore,
    },
    {
      id: 'android',
      alt: 'Get GYMPLY on Google Play',
      badgeSrc: '/gymply/badge-googleplay.png',
      url: PORTFOLIO_LINKS.gymplyGooglePlay,
    },
    {
      id: 'pwa',
      alt: 'Open GYMPLY in your browser — Launch web app',
      badgeSrc: '/gymply/badge-pwa.png',
      url: PORTFOLIO_LINKS.gymplyPwa,
    },
    {
      id: 'github',
      alt: 'Get GYMPLY source and APK on GitHub',
      badgeSrc: '/gymply/badge-github.png',
      url: PORTFOLIO_LINKS.gymplyRepo,
    },
  ],
  websiteUrl: PORTFOLIO_LINKS.gymply,
  apkUrl: PORTFOLIO_LINKS.gymplyApk,
};

export interface ProfileEntry {
  shortTag: string;
  fullLabel: string;
  title: string;
  subtitle: string;
  detail: string;
  accent: string;
  url?: string;
}

export const PROFILE_ENTRIES: readonly ProfileEntry[] = [
  {
    shortTag: 'NAME',
    fullLabel: 'NAME',
    title: 'Jeremy Huchshorn',
    subtitle: 'Flutter Developer',
    detail: 'Indie Flutter & Dart Developer · Alkmaar, The Netherlands',
    accent: 'var(--apple-orange)',
  },
  {
    shortTag: 'DEV',
    fullLabel: 'DEVELOPER ALIAS',
    title: 'plotsklapps',
    subtitle: 'Indie app maker',
    detail: 'Crafting fast, focused Flutter apps & web tools',
    accent: 'var(--apple-blue)',
  },
  {
    shortTag: 'WEB',
    fullLabel: 'WEBSITE',
    title: 'plotsklapps.dev',
    subtitle: 'Portfolio & web apps',
    detail: 'Interactive iOS/iPadOS web portfolio',
    accent: 'var(--apple-green)',
  },
  {
    shortTag: 'GIT',
    fullLabel: 'GITHUB',
    title: 'github.com/plotsklapps',
    subtitle: 'Open source code',
    detail: 'Tap to open repositories',
    accent: 'var(--apple-purple)',
    url: PORTFOLIO_LINKS.github,
  },
];

export interface PortfolioProject {
  name: string;
  tagline: string;
  description: string;
  accent: string;
  accentTint: string;
  status: string;
  url?: string;
}

export const PORTFOLIO_PROJECTS: readonly PortfolioProject[] = [
  {
    name: 'GYMPLY',
    tagline: 'Free offline workout tracker · iOS, Android & Web',
    description:
      'A 100% free, ad-free, open-source offline workout tracker built in Flutter with 4,000+ exercises, Live Activities, and muscle heatmaps. Live on App Store, Google Play, GitHub APK & gymply.app.',
    accent: '#FCB075',
    accentTint: 'rgba(252, 176, 117, 0.18)',
    status: 'Featured',
    url: PORTFOLIO_LINKS.gymply,
  },
  {
    name: 'TRDLTOOL',
    tagline: 'Smart everyday utility app',
    description:
      'A lightweight, fast utility built with Flutter & Dart to streamline repetitive daily workflows with zero clutter.',
    accent: 'var(--apple-blue)',
    accentTint: 'rgba(10, 132, 255, 0.18)',
    status: 'In Progress',
  },
  {
    name: 'TODAILY',
    tagline: 'Minimal daily tasks & habits',
    description:
      'A crisp daily to-do and habit tracker designed around calm focus — finish what matters today without overwhelming backlogs.',
    accent: 'var(--apple-green)',
    accentTint: 'rgba(48, 209, 88, 0.18)',
    status: 'Shipped',
  },
  {
    name: 'PLOTSKLAPPS',
    tagline: 'Indie Flutter studio & portfolio',
    description:
      'My personal brand, open-source experiments, and interactive web portfolio crafted from Alkmaar, NL.',
    accent: 'var(--apple-purple)',
    accentTint: 'rgba(191, 90, 242, 0.18)',
    status: 'Live',
  },
];

export interface PortfolioNote {
  id: string;
  title: string;
  body: string;
  updatedLabel: string;
}

export const INITIAL_NOTES: PortfolioNote[] = [
  {
    id: 'welcome',
    title: 'Welcome to my phone',
    body:
      'Hey! I am Jeremy Huchshorn (plotsklapps), an indie Flutter developer based in Alkmaar, The Netherlands.\n\n' +
      'Everything you see here is built in pure HTML, CSS & TypeScript to load instantaneously and feel like peeking into my actual iPhone Air / iPad mini.\n\n' +
      'Feel free to tap around, try the Calculator, browse my Projects, or drop me a message in Messages!',
    updatedLabel: 'Pinned',
  },
  {
    id: 'projects',
    title: 'What I am building',
    body:
      '• GYMPLY — Clean, focused gym & workout tracker.\n' +
      '• TRDLTOOL — Practical everyday utility tool.\n' +
      '• TODAILY — Minimal daily task & habit companion.\n' +
      '• PLOTSKLAPPS — My indie studio & open-source playground.',
    updatedLabel: 'Today',
  },
  {
    id: 'stack',
    title: 'Favorite stack',
    body:
      '• Flutter & Dart (iOS, Android)\n' +
      '• Pure HTML, CSS & TypeScript for blazing-fast web experiences\n' +
      '• Clean UI craft & smooth 120Hz micro-interactions\n' +
      '• Firebase & serverless backends',
    updatedLabel: 'Alkmaar',
  },
];

export interface ClockAlarm {
  id: string;
  hour: number;
  minute: number;
  label: string;
  repeatLabel: string;
  enabled: boolean;
}

export const INITIAL_ALARMS: ClockAlarm[] = [
  {
    id: 'coffee',
    hour: 7,
    minute: 15,
    label: 'Coffee & Flutter news',
    repeatLabel: 'Every day',
    enabled: true,
  },
  {
    id: 'gymply',
    hour: 8,
    minute: 30,
    label: 'GYM time with GYMPLY',
    repeatLabel: 'Mon, Wed, Fri',
    enabled: true,
  },
  {
    id: 'trdltool',
    hour: 13,
    minute: 0,
    label: 'Meeting Timo for TRDLtool',
    repeatLabel: 'Weekdays',
    enabled: true,
  },
  {
    id: 'todaily',
    hour: 17,
    minute: 0,
    label: 'Daily check-in with TODAILY',
    repeatLabel: 'Weekdays',
    enabled: true,
  },
  {
    id: 'plotsklapps',
    hour: 20,
    minute: 30,
    label: 'Side projects · plotsklapps',
    repeatLabel: 'Tue, Thu, Sun',
    enabled: false,
  },
];

export interface ChatMessage {
  text: string;
  isFromVisitor: boolean;
  timeLabel: string;
}

export const INITIAL_MESSAGES: ChatMessage[] = [
  {
    text: 'Hey there! Welcome to my portfolio 👋',
    isFromVisitor: false,
    timeLabel: 'Alkmaar, NL',
  },
  {
    text:
      'Want to chat about Flutter, GYMPLY, or a project together? ' +
      'Type a message below and send it straight to me.',
    isFromVisitor: false,
    timeLabel: 'Just now',
  },
];
