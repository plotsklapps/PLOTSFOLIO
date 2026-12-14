import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plotsfolio/device/device_shell.dart';
import 'package:plotsfolio/os/apple_os_root.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/universal_scroll_configuration.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:plotsfolio/state/alkmaar_weather.dart';
import 'package:plotsfolio/state/analytics.dart';
import 'package:plotsfolio/state/battery_state.dart';
import 'package:plotsfolio/state/x_gallery_state.dart';

/// Application entry point.
///
/// Starts live background state updaters (Netherlands clock, Alkmaar weather,
/// and device battery monitoring) before mounting the simulated Apple device.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    // Expose Flutter's semantic DOM tree on web for screen readers and
    // JS-rendering search crawlers (such as Googlebot).
    SemanticsBinding.instance.ensureSemantics();
  }
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

  startAlkmaarClock();
  startAnalytics();
  unawaited(fetchAlkmaarWeather());
  unawaited(startBatteryMonitoring());
  unawaited(fetchGalleryPosts());

  runApp(const MainEntry());
}

/// Root widget configuring the dark studio theme, Apple-first system font
/// stack, and universal multi-pointer scrolling across all browsers and OSes.
class MainEntry extends StatelessWidget {
  const MainEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jeremy Huchshorn · plotsklapps',
      scrollBehavior: const UniversalScrollBehavior(),
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ApplePalette.studioBackground,
        fontFamilyFallback: ApplePalette.systemFontFallback,
      ),
      home: UniversalScrollConfiguration(
        child: Scaffold(
          backgroundColor: ApplePalette.studioBackground,
          body: DeviceShell(
            builder: (BuildContext context, DeviceFormFactor formFactor) {
              return AppleOsRoot(formFactor: formFactor);
            },
          ),
        ),
      ),
    );
  }
}
