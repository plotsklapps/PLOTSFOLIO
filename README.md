# Plotsfolio (`plotsklapps.dev`)

Interactive Flutter Web portfolio for **Jeremy Huchshorn (`plotsklapps`)**, built in native Flutter & Dart to look and feel like peeking into Jeremy's own **iPhone Air** (on mobile viewports) or **iPad mini 8 in landscape** (on tablet & desktop viewports).

## Highlights

- **Responsive Apple Hardware Shells (`lib/device/device_shell.dart`):** iPhone Air (`< 700px`) with Dynamic Island, and forced-landscape iPad mini 8 (`>= 700px`), both scaling cleanly to any screen size.
- **iOS 26 / iPadOS 26 Liquid Glass UI (`lib/os/`):** Native `CustomPainter` dark wave wallpaper, `ContinuousRectangleBorder` + `BackdropFilter` Liquid Glass surfaces, handcrafted Apple squircle icons, physics-based `CupertinoMotion` spring animations powered by `motor`, and universal multi-pointer swipe/scroll support (`lib/os/universal_scroll_configuration.dart`).
- **Live Alkmaar State (`lib/state/`):** Always synced to Netherlands (`Europe/Amsterdam`) local time with automatic CET/CEST DST, live Alkmaar weather via Open-Meteo, and live device battery readout (`battery_plus` with graceful `72%` WebKit fallback).
- **Interactive Mini-Apps (`lib/os/apps/`):** Built-in **Calculator**, **Notes** (read, edit, and create notes), **Messages** (contact thread), **Clock** (personal daily alarms + functional silent countdown timer), plus detail views for **About**, **Projects** (`GYMPLY`, `TRDLTOOL`, `TODAILY`, `PLOTSKLAPPS`), and **Alkmaar Weather**.

## Project Structure

```text
lib/
├── main.dart                  # App entry point & background state startup
├── data/
│   └── portfolio_data.dart    # Single source of truth for profile, projects & links
├── device/
│   └── device_shell.dart      # Responsive iPhone Air & landscape iPad mini 8 frames
├── os/
│   ├── apple_icons.dart       # Native Apple squircle icons
│   ├── apple_os_root.dart     # Lock Screen ↔ Home Screen ↔ App host coordinator
│   ├── apple_palette.dart     # Shared iOS 26 dark-mode colors & typography tokens
│   ├── home_screen.dart       # iPhone Air & iPad mini 8 Home Screen + Liquid Glass Dock
│   ├── ios_wallpaper.dart     # Native dark wave wallpaper painter
│   ├── liquid_glass.dart      # Reusable Liquid Glass frosted container
│   ├── lock_screen.dart       # Interactive Lock Screen (swipe, scroll, or tap to unlock)
│   ├── status_bar.dart        # iOS Dynamic Island & iPadOS status bar
│   ├── tap_target.dart        # Shared multi-pointer click/tap wrapper
│   ├── universal_scroll_configuration.dart
│   ├── apps/                  # Calculator, Clock, Messages, Notes, About/Projects/Weather
│   └── widgets/               # Calendar About, AMS Clock, Alkmaar Weather, Projects, Lock Clock
└── state/                     # Signals state for Alkmaar time, weather, battery & OS apps
```

## Commands

```bash
flutter run -d chrome   # Run locally in Chrome
flutter analyze         # Static analysis (very_good_analysis)
flutter test            # Widget & UX regression tests
flutter build web       # Production web bundle (build/web)
```
