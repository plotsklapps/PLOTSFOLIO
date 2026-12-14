import 'package:flutter/widgets.dart';
import 'package:motor/motor.dart';
import 'package:plotsfolio/device/device_shell.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/apps/calculator_app.dart';
import 'package:plotsfolio/os/apps/clock_app.dart';
import 'package:plotsfolio/os/apps/info_apps.dart';
import 'package:plotsfolio/os/apps/messages_app.dart';
import 'package:plotsfolio/os/apps/notes_app.dart';
import 'package:plotsfolio/os/apps/photos_app.dart';
import 'package:plotsfolio/os/home_screen.dart';
import 'package:plotsfolio/os/ios_wallpaper.dart';
import 'package:plotsfolio/os/lock_screen.dart';
import 'package:plotsfolio/os/status_bar.dart';
import 'package:plotsfolio/state/os_state.dart';
import 'package:signals/signals_flutter.dart';

/// Shared `motor` tracks for orchestrating Home Screen unlock and app
/// open/close spring animations on single tickers.
final Track<double> _homeScaleTrack = Track<double>(
  const SingleMotionConverter(),
  initial: 0.94,
  motion: AppleMotions.smooth,
  debugLabel: 'homeScale',
);
final Track<double> _homeOpacityTrack = Track<double>(
  const SingleMotionConverter(),
  initial: 0,
  motion: AppleMotions.smooth,
  debugLabel: 'homeOpacity',
);
final Track<double> _appScaleTrack = Track<double>(
  const SingleMotionConverter(),
  initial: 0.90,
  motion: AppleMotions.snappy,
  debugLabel: 'appScale',
);
final Track<double> _appOpacityTrack = Track<double>(
  const SingleMotionConverter(),
  initial: 0,
  motion: AppleMotions.snappy,
  debugLabel: 'appOpacity',
);

/// Root OS surface mounted inside [DeviceShell] that coordinates the dark
/// iOS 26 wallpaper, Lock Screen, Home Screen, open mini-apps, and status bar.
///
/// All OS transitions (unlocking, Home Screen scale-in, and launching/closing
/// apps) are driven by `motor` physics springs.
class AppleOsRoot extends SignalStatefulWidget {
  const AppleOsRoot({
    required this.formFactor,
    super.key,
  });

  final DeviceFormFactor formFactor;

  @override
  State<AppleOsRoot> createState() => _AppleOsRootState();
}

class _AppleOsRootState extends State<AppleOsRoot> {
  /// Retains the most recently opened app while its exit spring plays out so
  /// closing an app animates smoothly back into the Home Screen.
  ActiveOsApp _displayedApp = ActiveOsApp.none;

  @override
  Widget build(BuildContext context) {
    final bool isIpad = widget.formFactor == DeviceFormFactor.ipadMini8;
    final bool isLocked = sIsLocked.value;
    final ActiveOsApp activeApp = sActiveApp.value;
    final bool appIsOpen = activeApp != ActiveOsApp.none;

    if (appIsOpen) {
      _displayedApp = activeApp;
    }

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // Persistent sculpted iOS 26 dark wave wallpaper.
        IosWallpaper(dimmed: !isLocked && appIsOpen),

        // Home Screen layer: springs smoothly up in scale & opacity on unlock.
        TrackBuilder(
          debugLabel: 'HomeScreenUnlock',
          animations: <TrackAnimation<Object>>[
            _homeScaleTrack(<TrackStep<double>>[
              TrackStep<double>.to(isLocked ? 0.94 : 1),
            ]),
            _homeOpacityTrack(<TrackStep<double>>[
              TrackStep<double>.to(isLocked ? 0 : 1),
            ]),
          ],
          builder: (
            BuildContext context,
            TrackValueReader value,
            Widget? child,
          ) {
            return Transform.scale(
              scale: value(_homeScaleTrack),
              child: Opacity(
                opacity: value(_homeOpacityTrack).clamp(0, 1),
                child: child,
              ),
            );
          },
          child: IgnorePointer(
            ignoring: isLocked || appIsOpen,
            child: AppleHomeScreen(isIpad: isIpad),
          ),
        ),

        // In-device App Host: springs open from 90% -> 100% scale & fades in,
        // and reverses smoothly back out when returning Home.
        TrackBuilder(
          debugLabel: 'AppHostTransition',
          animations: <TrackAnimation<Object>>[
            _appScaleTrack(<TrackStep<double>>[
              TrackStep<double>.to(appIsOpen ? 1 : 0.90),
            ]),
            _appOpacityTrack(<TrackStep<double>>[
              TrackStep<double>.to(appIsOpen ? 1 : 0),
            ]),
          ],
          builder: (
            BuildContext context,
            TrackValueReader value,
            Widget? child,
          ) {
            final double opacity = value(_appOpacityTrack).clamp(0, 1);
            if (_displayedApp == ActiveOsApp.none ||
                (!appIsOpen && opacity <= 0.01)) {
              return const SizedBox.shrink();
            }

            return IgnorePointer(
              ignoring: !appIsOpen,
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: value(_appScaleTrack),
                  child: _buildActiveApp(_displayedApp, isIpad),
                ),
              ),
            );
          },
        ),

        // Lock Screen layer: slides upward off-screen via Cupertino spring.
        SingleMotionBuilder(
          debugLabel: 'LockScreenSlide',
          value: isLocked ? 0 : -1,
          motion: AppleMotions.smooth,
          builder: (BuildContext context, double offsetY, Widget? child) {
            return FractionalTranslation(
              translation: Offset(0, offsetY),
              child: child,
            );
          },
          child: IgnorePointer(
            ignoring: !isLocked,
            child: AppleLockScreen(
              isIpad: isIpad,
              isActive: isLocked,
              onUnlock: () => sIsLocked.value = false,
            ),
          ),
        ),

        // Persistent iOS / iPadOS Status Bar (and Dynamic Island on iPhone).
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AppleStatusBar(isIpad: isIpad),
        ),
      ],
    );
  }

  Widget _buildActiveApp(ActiveOsApp app, bool isIpad) {
    switch (app) {
      case ActiveOsApp.none:
        return const SizedBox.shrink(key: ValueKey<String>('none'));
      case ActiveOsApp.calculator:
        return IosCalculatorApp(
          key: const ValueKey<String>('calculator'),
          isIpad: isIpad,
        );
      case ActiveOsApp.notes:
        return IosNotesApp(
          key: const ValueKey<String>('notes'),
          isIpad: isIpad,
        );
      case ActiveOsApp.messages:
        return IosMessagesApp(
          key: const ValueKey<String>('messages'),
          isIpad: isIpad,
        );
      case ActiveOsApp.about:
        return IosAboutCalendarApp(
          key: const ValueKey<String>('about'),
          isIpad: isIpad,
        );
      case ActiveOsApp.projects:
        return IosProjectsApp(
          key: const ValueKey<String>('projects'),
          isIpad: isIpad,
        );
      case ActiveOsApp.weather:
        return IosAlkmaarWeatherApp(
          key: const ValueKey<String>('weather'),
          isIpad: isIpad,
        );
      case ActiveOsApp.clock:
        return IosClockApp(
          key: const ValueKey<String>('clock'),
          isIpad: isIpad,
        );
      case ActiveOsApp.photos:
        return IosPhotosApp(
          key: const ValueKey<String>('photos'),
          isIpad: isIpad,
        );
    }
  }
}
