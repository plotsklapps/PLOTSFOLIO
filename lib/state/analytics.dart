import 'dart:convert';

import 'package:plotsfolio/state/analytics_stub.dart'
    if (dart.library.js_interop) 'package:plotsfolio/state/analytics_web.dart'
    as bridge;
import 'package:plotsfolio/state/os_state.dart';
import 'package:signals/signals_flutter.dart';

/// Current simulated device form factor attached to analytics properties
/// (`iphone_air` or `ipad_mini_8`).
String _currentDevice = 'iphone_air';

String? _currentPath;
DateTime? _screenEnteredAt;
EffectCleanup? _screenEffectCleanup;

/// Records which simulated hardware shell is active (`iphone_air` or
/// `ipad_mini_8`) so PostHog events show mobile vs. tablet/desktop usage.
void setAnalyticsDevice(String device) {
  _currentDevice = device;
}

/// Starts automatic cookieless virtual-page & screen-duration tracking by
/// observing [sIsLocked] and [sActiveApp].
///
/// Every transition emits:
/// 1. `screen_duration` with elapsed seconds on the screen being left, and
/// 2. a virtual `$pageview` (`/lockscreen`, `/home`, `/photos`, `/clock`, …)
///    so PostHog Web Analytics displays each mini-app in its Pages report.
void startAnalytics() {
  _screenEffectCleanup?.call();
  _screenEffectCleanup = effect(() {
    final bool isLocked = sIsLocked.value;
    final ActiveOsApp activeApp = sActiveApp.value;

    final (String path, String title) = _routeFor(isLocked, activeApp);
    if (path == _currentPath) return;

    final DateTime now = DateTime.now();
    if (_currentPath != null && _screenEnteredAt != null) {
      final int elapsedSeconds = now.difference(_screenEnteredAt!).inSeconds;
      if (elapsedSeconds > 0) {
        trackEvent(
          'screen_duration',
          <String, Object>{
            'screen': _currentPath!,
            'duration_seconds': elapsedSeconds,
          },
        );
      }
    }

    _currentPath = path;
    _screenEnteredAt = now;

    bridge.jsTrackPage(
      path,
      title,
      jsonEncode(<String, Object>{'device_shell': _currentDevice}),
    );

    if (!isLocked && activeApp != ActiveOsApp.none) {
      trackEvent(
        'open_app',
        <String, Object>{'app': activeApp.name},
      );
    }
  });
}

/// Emits a custom cookieless PostHog event with optional structured properties.
void trackEvent(
  String eventName, [
  Map<String, Object> properties = const <String, Object>{},
]) {
  final Map<String, Object> payload = <String, Object>{
    'device_shell': _currentDevice,
    ...properties,
  };
  bridge.jsTrackEvent(eventName, jsonEncode(payload));
}

(String, String) _routeFor(bool isLocked, ActiveOsApp app) {
  if (isLocked) return ('/lockscreen', 'Lock Screen');
  switch (app) {
    case ActiveOsApp.none:
      return ('/home', 'Home Screen');
    case ActiveOsApp.calculator:
      return ('/calculator', 'Calculator');
    case ActiveOsApp.notes:
      return ('/notes', 'Notes');
    case ActiveOsApp.messages:
      return ('/messages', 'Messages');
    case ActiveOsApp.about:
      return ('/about', 'About Jeremy');
    case ActiveOsApp.projects:
      return ('/projects', 'Projects');
    case ActiveOsApp.weather:
      return ('/weather', 'Alkmaar Weather');
    case ActiveOsApp.clock:
      return ('/clock', 'Clock & Alarms');
    case ActiveOsApp.photos:
      return ('/photos', 'Photos Gallery');
  }
}
