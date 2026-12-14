import 'package:flutter/widgets.dart';
import 'package:motor/motor.dart';

/// Shared Apple iOS 26 / iPadOS 26 dark-mode design tokens used across the
/// simulated device hardware, Liquid Glass surfaces, and built-in mini-apps.
abstract final class ApplePalette {
  /// Deep dark ambient backdrop rendered behind the device frame.
  static const Color studioBackground = Color(0xFF050609);

  /// Pure OLED black canvas used by Clock and Calculator.
  static const Color oledBlack = Color(0xFF000000);

  /// Dark elevated surface used for grouped iOS rows and sheets.
  static const Color surfaceDark = Color(0xFF1C1C1E);

  /// Slightly lighter dark card surface (e.g. incoming iMessage bubbles).
  static const Color cardDark = Color(0xFF262629);

  /// Neutral dark gray used for secondary controls and disabled tracks.
  static const Color controlGray = Color(0xFF2C2C2E);

  /// Signature Apple system accent colors (dark mode variants).
  static const Color blue = Color(0xFF0A84FF);
  static const Color blueLight = Color(0xFF479EFF);
  static const Color orange = Color(0xFFFF9F0A);
  static const Color green = Color(0xFF30D158);
  static const Color purple = Color(0xFFBF5AF2);
  static const Color yellow = Color(0xFFFFD60A);
  static const Color red = Color(0xFFFF453A);

  /// Pure white & common translucent white opacities for dark-mode text.
  static const Color white = Color(0xFFFFFFFF);
  static const Color white90 = Color(0xE6FFFFFF);
  static const Color white60 = Color(0x99FFFFFF);
  static const Color white50 = Color(0x80FFFFFF);
  static const Color hairline = Color(0x22FFFFFF);

  /// Tabular (monospaced) digits so live clocks and timers never jitter
  /// horizontally when seconds or minutes tick.
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// System font stack prioritizing Apple's native SF Pro on Apple platforms
  /// while falling back gracefully to clean sans-serifs on other OSes.
  static const List<String> systemFontFallback = <String>[
    '-apple-system',
    'SF Pro Display',
    'SF Pro Text',
    'BlinkMacSystemFont',
    'Helvetica Neue',
    'sans-serif',
  ];
}

/// Shared `motor` physics presets mirroring Apple's SwiftUI spring tokens so
/// every transition, icon tap, and gesture feels cohesively iOS/iPadOS.
abstract final class AppleMotions {
  /// Smooth, critically damped spring for Lock & Home Screen transitions.
  static const CupertinoMotion smooth = CupertinoMotion.smooth(
    duration: Duration(milliseconds: 420),
  );

  /// Snappy spring with subtle bounce for launching and closing in-device apps.
  static const CupertinoMotion snappy = CupertinoMotion.snappy(
    duration: Duration(milliseconds: 300),
  );

  /// Crisp tactile spring for app icon presses, calculator keys & toggles.
  static const CupertinoMotion press = CupertinoMotion.snappy(
    duration: Duration(milliseconds: 210),
  );

  /// Low-response interactive spring for snapping gestures back into place.
  static const CupertinoMotion interactive = CupertinoMotion.interactive();

  /// Gentle smooth spring used for the Lock Screen swipe-up chevron pulse.
  static const CupertinoMotion pulse = CupertinoMotion.smooth(
    duration: Duration(milliseconds: 900),
  );
}
