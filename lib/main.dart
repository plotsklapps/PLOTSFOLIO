import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plotsfolio/device/device_shell.dart';
import 'package:plotsfolio/os/apple_os_root.dart';
import 'package:plotsfolio/os/universal_scroll_configuration.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:plotsfolio/state/alkmaar_weather.dart';
import 'package:plotsfolio/state/battery_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

  startAlkmaarClock();
  unawaited(fetchAlkmaarWeather());
  unawaited(startBatteryMonitoring());

  runApp(const MainEntry());
}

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
        scaffoldBackgroundColor: const Color(0xFF050609),
        fontFamilyFallback: const <String>[
          '-apple-system',
          'SF Pro Display',
          'SF Pro Text',
          'BlinkMacSystemFont',
          'Helvetica Neue',
          'sans-serif',
        ],
      ),
      home: UniversalScrollConfiguration(
        child: Scaffold(
          backgroundColor: const Color(0xFF050609),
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
