import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:signals/signals_flutter.dart';

final Battery _battery = Battery();

/// Live battery percentage (0–100) of the visitor's device when exposed by the
/// OS or browser (Chromium / Chrome / Edge / native). Falls back to 72 on
/// browsers that intentionally disable the Web Battery API (Safari / Firefox).
final Signal<int> sBatteryLevel = signal<int>(
  72,
  options: const SignalOptions<int>(name: 'sBatteryLevel'),
);

/// Whether the visitor's device is currently charging.
final Signal<bool> sIsCharging = signal<bool>(
  false,
  options: const SignalOptions<bool>(name: 'sIsCharging'),
);

Timer? _batteryTimer;
StreamSubscription<BatteryState>? _batteryStateSub;

/// Starts reading and monitoring the live device battery level without
/// requiring any user permission prompts.
Future<void> startBatteryMonitoring() async {
  await _refreshBattery();

  await _batteryStateSub?.cancel();
  try {
    _batteryStateSub = _battery.onBatteryStateChanged.listen(
      (BatteryState state) {
        sIsCharging.value = state == BatteryState.charging;
        unawaited(_refreshBattery());
      },
      onError: (_) {},
    );
  } on Exception {
    // Some browsers (e.g. Safari/Firefox) do not expose Battery Status API.
  }

  _batteryTimer?.cancel();
  _batteryTimer = Timer.periodic(const Duration(minutes: 1), (_) {
    unawaited(_refreshBattery());
  });
}

Future<void> _refreshBattery() async {
  try {
    final int level = await _battery.batteryLevel;
    final BatteryState state = await _battery.batteryState;
    // WebKit (all iOS browsers, Safari) & Firefox return 0 / unknown when
    // the Web Battery API is unavailable; keep the 72% fallback in that case.
    if (level > 0 && level <= 100) {
      sBatteryLevel.value = level;
      sIsCharging.value = state == BatteryState.charging;
    }
  } on Exception {
    // Keep fallback level gracefully when Battery API is unavailable.
  }
}
