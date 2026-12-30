<div align="center">

<img src="assets/images/plotsklappsIcon.png" alt="plotsklapps icon" width="84" />

# PLOTSFOLIO

**Peeking into Jeremy Huchshorn's (`plotsklapps`) iPhone Air & iPad mini, built in pure HTML, CSS & TypeScript with zero runtime dependencies.**

[![Live Site](https://img.shields.io/badge/LIVE-plotsklapps.dev-0A84FF?style=for-the-badge&logo=safari&logoColor=white)](https://plotsklapps.dev)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.8-3178C6?style=for-the-badge&logo=typescript&logoColor=white)](https://www.typescriptlang.org)
[![Vite](https://img.shields.io/badge/Vite-6-646CFF?style=for-the-badge&logo=vite&logoColor=white)](https://vite.dev)
[![Firebase Hosting](https://img.shields.io/badge/Firebase-Hosting-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)

</div>

---

## 👋 About This Portfolio

Hey! I'm **Jeremy Huchshorn (`plotsklapps`)**, an indie Flutter & Dart developer and train dispatcher based in **Alkmaar, The Netherlands**.

Instead of a traditional scrolling resume, **Plotsfolio** lets visitors interact directly with *my* device, loading instantaneously in pure HTML, CSS & TypeScript at native 60/120fps:

- 📱 **On mobile (`< 700px`)** you hold an ultra-thin titanium **iPhone Air** with Dynamic Island.
- 💻 **On tablet & desktop (`>= 700px`)** it adapts into a forced-landscape **iPad mini 8** with an iPadOS status bar and floating Liquid Glass dock.
- 🌍 **Always synced to Alkmaar, NL:** the Lock Screen, Status Bar, and analog `AMS` Clock always show my local Netherlands time (`Europe/Amsterdam`), and the Weather widget always reflects live weather in Alkmaar.

---

## ✨ What's Inside the Device

- **iOS 26 Liquid Glass Lock Screen:** Stretched vector glass clock, live Alkmaar date/time, `plotsklapps` branding & `:P` notification icon, working Flashlight toggle, and GPU-accelerated swipe-up / scroll / tap-to-unlock.
- **Calendar (About Me):** Styled like Apple Calendar with my vertical `plotsklapps` logo, dev alias, website (`plotsklapps.dev`), and GitHub. Tapping opens my full personal **About Jeremy** story and direct links.
- **GYMPLY. Featured Spotlight & Home Icon:** Tapping the **GYMPLY.** app icon on the Home Screen (or opening Projects) focuses on my flagship offline workout tracker (`gymply.org`), complete with interactive zoomable app screenshots and official App Store, Google Play, GitHub, and Web PWA (`gymply.app`) badges, alongside **TRDLTOOL**, **TODAILY**, and **PLOTSKLAPPS**.
- **AMS Clock → Alarms & Timers:** Live ticking analog clock opening a dark iOS Clock app with my personal alarms (*08:30 GYM time with GYMPLY*, *13:00 Meeting Timo for TRDLtool*, etc.) plus a working silent Countdown Timer.
- **Alkmaar Weather:** Live Alkmaar conditions, temperature, wind speed, and daily high/low from Open-Meteo.
- **Photos (X Feed Gallery):** Apple Photos gallery synced from `@plotsklapps` on X via GitHub Actions + Cloud Firestore (`plotsklapps-dev/x_posts`), with 100-post prefetch, infinite scroll lazy loading, and a fullscreen lightbox viewer.
- **Messages:** iMessage-style contact app with direct links to `plotsklapps@gmail.com`, X, and GitHub.
- **Notes:** Interactive Apple Notes app (split-view on iPad, list + editor on iPhone) where visitors can read, edit, or create notes.
- **Calculator:** Dark-mode iOS Calculator with keyboard support.

---

## ⚡ Architecture, SEO & Privacy

- **Zero Runtime Dependencies (~41 KB gzipped):** Pure HTML, modern CSS (`backdrop-filter`, GPU-composited `translate3d`), inline SVG icons & wallpaper, and strict TypeScript bundled with Vite (`dist/`).
- **Deep Routes & Semantic SEO:** Clean History API routes (`/about`, `/projects`, `/photos`, `/messages`, `/clock`, `/weather`, `/notes`, `/calculator`) with dynamic `<title>` & `<link rel="canonical">`, `rel="me"` identity links, JSON-LD structured data, Open Graph / X Card preview (`public/og-image.png`), and `public/sitemap.xml`.
- **AI Discoverability:** Ships `public/llms.txt` and `public/llms-full.txt` (`llmstxt.org` standard) plus AI-friendly `public/robots.txt`.
- **100% Cookieless EU Analytics:** Privacy-first PostHog EU tracking (`cookieless_mode: 'always'`, zero cookies, zero `localStorage`, no cookie banner).

### Project Structure

```text
├── index.html             # Semantic HTML, SEO, Open Graph, JSON-LD & cookieless PostHog EU
├── public/                # Static assets copied to dist/ (brand logos, GYMPLY assets, og-image, llms.txt, sitemap, robots)
├── src/
│   ├── main.ts            # Responsive device scaling & OS bootstrap
│   ├── data/              # Single source of truth for profile, projects, GYMPLY showcase, alarms, notes & messages
│   ├── state/             # Reactive store, History router, Alkmaar time/weather, battery, Firestore & analytics
│   ├── ui/                # Inline SVG icons, wallpaper, Lock Screen, Home Screen & all 8 mini-apps
│   └── styles/            # Apple iOS 26 tokens, device shells, Lock/Home Screen & app styles
└── .github/               # Scheduled GitHub Action syncing @plotsklapps X posts into Cloud Firestore
```

---

## 🚀 Running Locally

```bash
# Install dev dependencies (Vite + TypeScript only — zero runtime packages)
npm install

# Start local dev server
npm run dev

# Type-check & build production bundle into dist/
npm run build

# Deploy to Firebase Hosting
firebase deploy
```

---

## 📬 Connect with Me

<div align="center">

[![Website](https://img.shields.io/badge/Website-plotsklapps.dev-0A84FF?style=for-the-badge&logo=googlechrome&logoColor=white)](https://plotsklapps.dev)
[![GitHub](https://img.shields.io/badge/GitHub-plotsklapps-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/plotsklapps)
[![X](https://img.shields.io/badge/X-@plotsklapps-000000?style=for-the-badge&logo=x&logoColor=white)](https://x.com/plotsklapps)
[![Instagram](https://img.shields.io/badge/Instagram-@gymply.app-E4405F?style=for-the-badge&logo=instagram&logoColor=white)](https://instagram.com/gymply.app)

</div>
