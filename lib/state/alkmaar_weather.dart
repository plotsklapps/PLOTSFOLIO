import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:http/http.dart' as http;
import 'package:signals/signals_flutter.dart';

/// Immutable snapshot of the current weather in Alkmaar, The Netherlands.
class AlkmaarWeather {
  const AlkmaarWeather({
    required this.temperature,
    required this.tempMax,
    required this.tempMin,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.conditionLabel,
    required this.icon,
    required this.isLive,
  });

  /// Realistic Alkmaar default shown while fetching or if offline.
  static const AlkmaarWeather fallback = AlkmaarWeather(
    temperature: 8,
    tempMax: 9,
    tempMin: 5,
    windSpeedKmh: 24,
    weatherCode: 3,
    conditionLabel: 'Wind',
    icon: CupertinoIcons.wind,
    isLive: false,
  );

  final double temperature;
  final double tempMax;
  final double tempMin;
  final double windSpeedKmh;
  final int weatherCode;
  final String conditionLabel;
  final IconData icon;
  final bool isLive;
}

/// Live signal holding the weather in Alkmaar, The Netherlands.
final Signal<AlkmaarWeather> sAlkmaarWeather = signal<AlkmaarWeather>(
  AlkmaarWeather.fallback,
  options: const SignalOptions<AlkmaarWeather>(name: 'sAlkmaarWeather'),
);

/// Fetches live Alkmaar weather from Open-Meteo (no API key required).
Future<void> fetchAlkmaarWeather() async {
  final Uri uri = Uri.parse(
    'https://api.open-meteo.com/v1/forecast'
    '?latitude=52.6324&longitude=4.7534'
    '&current=temperature_2m,weather_code,wind_speed_10m'
    '&daily=temperature_2m_max,temperature_2m_min'
    '&timezone=Europe%2FAmsterdam'
    '&forecast_days=1',
  );

  try {
    final http.Response response = await http.get(uri);
    if (response.statusCode != 200) return;

    final Object? decoded = jsonDecode(response.body);
    if (decoded is! Map<String, Object?>) return;

    final Object? currentObj = decoded['current'];
    final Object? dailyObj = decoded['daily'];
    if (currentObj is! Map<String, Object?> ||
        dailyObj is! Map<String, Object?>) {
      return;
    }

    final double temp = _asDouble(currentObj['temperature_2m'], 8);
    final double wind = _asDouble(currentObj['wind_speed_10m'], 20);
    final int code = _asInt(currentObj['weather_code'], 3);

    final List<Object?> maxList =
        (dailyObj['temperature_2m_max'] as List<Object?>?) ?? <Object?>[];
    final List<Object?> minList =
        (dailyObj['temperature_2m_min'] as List<Object?>?) ?? <Object?>[];

    final double maxTemp =
        maxList.isNotEmpty ? _asDouble(maxList.first, temp + 1) : temp + 1;
    final double minTemp =
        minList.isNotEmpty ? _asDouble(minList.first, temp - 3) : temp - 3;

    final (String label, IconData icon) = _describeWmoCode(code, wind);

    sAlkmaarWeather.value = AlkmaarWeather(
      temperature: temp,
      tempMax: maxTemp,
      tempMin: minTemp,
      windSpeedKmh: wind,
      weatherCode: code,
      conditionLabel: label,
      icon: icon,
      isLive: true,
    );
  } on Exception {
    // Keep fallback Alkmaar weather gracefully when offline or rate-limited.
  }
}

double _asDouble(Object? value, double fallback) {
  if (value is num) return value.toDouble();
  return fallback;
}

int _asInt(Object? value, int fallback) {
  if (value is num) return value.toInt();
  return fallback;
}

(String, IconData) _describeWmoCode(int code, double windSpeedKmh) {
  if (code == 0) return ('Clear', CupertinoIcons.sun_max_fill);
  if (code == 1 || code == 2) {
    return ('Partly Cloudy', CupertinoIcons.cloud_sun_fill);
  }
  if (code == 3) {
    if (windSpeedKmh >= 20) return ('Windy', CupertinoIcons.wind);
    return ('Cloudy', CupertinoIcons.cloud_fill);
  }
  if (code == 45 || code == 48) return ('Fog', CupertinoIcons.cloud_fog_fill);
  if (code >= 51 && code <= 67) {
    return ('Rain', CupertinoIcons.cloud_rain_fill);
  }
  if (code >= 71 && code <= 77) return ('Snow', CupertinoIcons.snow);
  if (code >= 80 && code <= 82) {
    return ('Showers', CupertinoIcons.cloud_heavyrain_fill);
  }
  if (code >= 95) return ('Thunderstorm', CupertinoIcons.cloud_bolt_rain_fill);
  return ('Windy', CupertinoIcons.wind);
}
