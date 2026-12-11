import 'package:flutter/widgets.dart';
import 'package:plotsfolio/device/device_shell.dart';
import 'package:plotsfolio/os/apps/calculator_app.dart';
import 'package:plotsfolio/os/apps/clock_app.dart';
import 'package:plotsfolio/os/apps/info_apps.dart';
import 'package:plotsfolio/os/apps/messages_app.dart';
import 'package:plotsfolio/os/apps/notes_app.dart';
import 'package:plotsfolio/os/home_screen.dart';
import 'package:plotsfolio/os/ios_wallpaper.dart';
import 'package:plotsfolio/os/lock_screen.dart';
import 'package:plotsfolio/os/status_bar.dart';
import 'package:plotsfolio/state/os_state.dart';
import 'package:signals/signals_flutter.dart';

/// Root OS surface mounted inside [DeviceShell] that coordinates the dark
/// iOS 26 wallpaper, Lock Screen, Home Screen, open mini-apps, and status bar.
class AppleOsRoot extends SignalWidget {
  const AppleOsRoot({
    required this.formFactor,
    super.key,
  });

  final DeviceFormFactor formFactor;

  @override
  Widget build(BuildContext context) {
    final bool isIpad = formFactor == DeviceFormFactor.ipadMini8;
    final bool isLocked = sIsLocked.value;
    final ActiveOsApp activeApp = sActiveApp.value;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // Persistent sculpted iOS 26 dark wave wallpaper.
        IosWallpaper(dimmed: !isLocked && activeApp != ActiveOsApp.none),

        // Home Screen layer (gently scales in when unlocking).
        AnimatedScale(
          scale: isLocked ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: isLocked ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: isLocked || activeApp != ActiveOsApp.none,
              child: AppleHomeScreen(isIpad: isIpad),
            ),
          ),
        ),

        // In-device App Host overlay with iOS spring-like zoom transition.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.92, end: 1).animate(animation),
                child: child,
              ),
            );
          },
          child: _buildActiveApp(activeApp, isIpad),
        ),

        // Lock Screen layer (slides & fades smoothly upward on unlock).
        AnimatedSlide(
          offset: isLocked ? Offset.zero : const Offset(0, -1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeInOutCubic,
          child: IgnorePointer(
            ignoring: !isLocked,
            child: AppleLockScreen(
              isIpad: isIpad,
              isActive: isLocked,
              onUnlock: () => sIsLocked.value = false,
            ),
          ),
        ),

        // Persistent iOS / iPadOS Status Bar (and Dynamic Island on iPhone Air).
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
    }
  }
}
