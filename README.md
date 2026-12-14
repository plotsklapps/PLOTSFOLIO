<div align="center">

<img src="assets/images/plotsklappsIcon.png" alt="plotsklapps icon" width="84" />

# PLOTSFOLIO

**Peeking into Jeremy Huchshorn's (`plotsklapps`) iPhone Air & iPad mini — built 100% in Flutter & Dart.**

[![Live Site](https://img.shields.io/badge/LIVE-plotsklapps.dev-0A84FF?style=for-the-badge&logo=safari&logoColor=white)](https://plotsklapps.dev)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase Hosting](https://img.shields.io/badge/Firebase-Hosting-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)

</div>

---

## 👋 About This Portfolio

Hey! I'm **Jeremy Huchshorn (`plotsklapps`)** — a Flutter developer and train dispatcher based in **Alkmaar, The Netherlands**.

Instead of a traditional scrolling resume, **Plotsfolio** lets visitors interact directly with *my* device:

- 📱 **On mobile (`< 700px`)** you hold an ultra-thin titanium **iPhone Air** with Dynamic Island.
- 💻 **On tablet & desktop (`>= 700px`)** it adapts into a forced-landscape **iPad mini 8** with an iPadOS status bar and floating Liquid Glass dock.
- 🌍 **Always synced to Alkmaar, NL** — the Lock Screen, Status Bar, and analog `AMS` Clock always show my local Netherlands time (CET/CEST with automatic EU DST), and the Weather widget always reflects live weather in Alkmaar.

---

## ✨ What's Inside the Device

### 🔒 iOS 26 Liquid Glass Lock Screen
- Tall, stretched **Liquid Glass** vector clock painted natively with `CustomPainter` (`PathFillType.evenOdd` — zero font distortion across browsers).
- Live Alkmaar date & time, owner portfolio notifications, and a working toggleable Flashlight button.
- Unlock smoothly by **swiping up**, **two-finger scrolling** on a trackpad/mouse wheel, or **tapping** — built to feel natural on phones, tablets, and desktops alike.

### 🧩 Interactive Widgets & Mini-Apps
| Widget / App | What it does |
| :--- | :--- |
| **Calendar (About Me)** | Styled like Apple Calendar, displaying my name, dev alias (`plotsklapps`), website (`plotsklapps.dev`), and GitHub. Tap to open the expanded **About Jeremy** view. |
| **AMS Clock → Alarms & Timers** | Live ticking analog clock set to `AMS` time. Tap to open an official-style dark iOS **Clock** app featuring personal daily alarms (*08:30 GYM time with GYMPLY*, *13:00 Meeting Timo for TRDLtool*, etc.) plus a working silent **Countdown Timer**. |
| **Alkmaar Weather** | Fetches live Alkmaar temperature, conditions, wind speed, and daily high/low from Open-Meteo (with a graceful offline fallback). |
| **Projects (Reminders)** | Apple Reminders–styled to-do card highlighting **GYMPLY**, **TRDLTOOL**, **TODAILY**, and **PLOTSKLAPPS**. |
| **Messages** | iMessage-style contact thread where visitors can type a message and jump straight to email (`hello@plotsklapps.dev`), X, or GitHub. |
| **Notes** | A real, simple Apple Notes app (split-view on iPad, list + editor on iPhone) with pre-loaded notes you can read, edit, or add to. |
| **Calculator** | Dark-mode iOS Calculator powered by `math_expressions`. |
| **Photos** | Apple Photos gallery synced from my `@plotsklapps` X posts via Cloud Firestore + GitHub Actions, with a `motor` spring fullscreen viewer and direct links back to X. |
| **Socials** | Native squircle links to **X** (`@plotsklapps`), **GitHub** (`@plotsklapps`), and **Instagram** (`@gymply.app`). |

---

## 🛠️ Tech Stack & Architecture

Built to stay lean, DRY, and strictly typed (`very_good_analysis`):

![Signals](https://img.shields.io/badge/State-Signals_7-5E5CE6?style=for-the-badge)
![Motor](https://img.shields.io/badge/Motion-Motor_2_(CupertinoMotion)-FF9F0A?style=for-the-badge)
![Cupertino](https://img.shields.io/badge/Icons-CupertinoIcons-30D158?style=for-the-badge)

- **Native Custom Painting:** The dark iOS 26 wave wallpaper, Liquid Glass specular borders (`ContinuousRectangleBorder` + `BackdropFilter`), tall Lock Screen numerals, analog `AMS` clock, and app squircle icons are all drawn in pure Flutter — no bulky image packs.
- **Physics-Based Motion (`motor`):** Every single transition, swipe snap-back, icon press, calculator key, and Lock Screen pulse runs on `motor` (`TrackBuilder`, `SingleMotionBuilder`, and SwiftUI-matched `CupertinoMotion` springs).
- **Reactive State (`signals`):** Fine-grained reactive updates using `SignalWidget` / `SignalStatefulWidget` for live Alkmaar time, weather, device battery (`battery_plus` with graceful `72%` WebKit fallback), notes, alarms, and messages.
- **Universal Multi-Pointer Input:** `UniversalScrollConfiguration` enables smooth iOS bouncing physics and drag/swipe gestures across touch, mouse, stylus/Apple Pencil, and trackpads.

### Project Structure

```text
lib/
├── main.dart                     # Entry point & background clock/weather/battery startup
├── data/
│   └── portfolio_data.dart       # Single source of truth for profile, projects & links
├── device/
│   └── device_shell.dart         # Responsive iPhone Air & forced-landscape iPad mini 8 frames
├── os/
│   ├── apple_icons.dart          # Handcrafted Apple-style squircle icons
│   ├── apple_os_root.dart        # Lock Screen ↔ Home Screen ↔ App host (motor springs)
│   ├── apple_palette.dart        # Shared iOS 26 colors, typography & AppleMotions presets
│   ├── home_screen.dart          # Adaptive iPhone & iPad Home Screen + Liquid Glass Dock
│   ├── ios_wallpaper.dart        # Native dark sculpted wave wallpaper painter
│   ├── liquid_glass.dart         # Reusable frosted Liquid Glass container
│   ├── lock_screen.dart          # Interactive Lock Screen (swipe, scroll, or tap)
│   ├── status_bar.dart           # Dynamic Island (iPhone) & iPadOS status bar
│   ├── tap_target.dart           # Shared multi-pointer click/tap wrapper
│   ├── universal_scroll_configuration.dart
│   ├── apps/                     # Calculator, Clock, Messages, Notes, About/Projects/Weather
│   └── widgets/                  # Calendar About, AMS Clock, Weather, Projects, Lock Clock
└── state/                        # Signals for Alkmaar time, weather, battery & OS apps
```

---

## 🚀 Running Locally

```bash
# Fetch dependencies
flutter pub get

# Run locally in Chrome
flutter run -d chrome

# Static analysis & widget/UX tests
flutter analyze
flutter test

# Build static web output (build/web)
flutter build web
```

---

## 📬 Connect with Me

<div align="center">

[![Website](https://img.shields.io/badge/Website-plotsklapps.dev-0A84FF?style=for-the-badge&logo=googlechrome&logoColor=white)](https://plotsklapps.dev)
[![GitHub](https://img.shields.io/badge/GitHub-plotsklapps-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/plotsklapps)
[![X](https://img.shields.io/badge/X-@plotsklapps-000000?style=for-the-badge&logo=x&logoColor=white)](https://x.com/plotsklapps)
[![Instagram](https://img.shields.io/badge/Instagram-@gymply.app-E4405F?style=for-the-badge&logo=instagram&logoColor=white)](https://instagram.com/gymply.app)

</div>
