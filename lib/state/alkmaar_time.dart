import 'dart:async';

import 'package:signals/signals_flutter.dart';

/// Returns the current wall-clock [DateTime] in Europe/Amsterdam (CET/CEST),
/// independent of the visitor's local browser timezone.
DateTime nowInAmsterdam() {
  final DateTime utcNow = DateTime.now().toUtc();
  final int offsetHours = _isAmsterdamDst(utcNow) ? 2 : 1;
  return utcNow.add(Duration(hours: offsetHours));
}

/// EU Daylight Saving Time runs from the last Sunday of March at 01:00 UTC
/// until the last Sunday of October at 01:00 UTC.
bool _isAmsterdamDst(DateTime utc) {
  final int year = utc.year;
  final DateTime dstStart = _lastSundayOfMonthUtc(year, 3, 1);
  final DateTime dstEnd = _lastSundayOfMonthUtc(year, 10, 1);
  return !utc.isBefore(dstStart) && utc.isBefore(dstEnd);
}

DateTime _lastSundayOfMonthUtc(int year, int month, int hourUtc) {
  final DateTime lastDayOfMonth = DateTime.utc(year, month + 1, 0, hourUtc);
  final int daysBackToSunday = lastDayOfMonth.weekday % 7;
  return lastDayOfMonth.subtract(Duration(days: daysBackToSunday));
}

/// Live signal holding the current time in Alkmaar / Amsterdam, NL.
final Signal<DateTime> sAlkmaarTime = signal<DateTime>(
  nowInAmsterdam(),
  options: const SignalOptions<DateTime>(name: 'sAlkmaarTime'),
);

Timer? _clockTimer;

/// Starts a 1-second timer keeping [sAlkmaarTime] synced to Netherlands time.
void startAlkmaarClock() {
  _clockTimer?.cancel();
  sAlkmaarTime.value = nowInAmsterdam();
  _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
    sAlkmaarTime.value = nowInAmsterdam();
  });
}

/// Formats `HH:mm` using 24-hour Dutch notation (e.g. `16:36`).
String formatAlkmaarHm(DateTime dt) {
  final String h = dt.hour.toString().padLeft(2, '0');
  final String m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

const List<String> _dutchWeekdays = <String>[
  'Maandag',
  'Dinsdag',
  'Woensdag',
  'Donderdag',
  'Vrijdag',
  'Zaterdag',
  'Zondag',
];

const List<String> _dutchWeekdaysShort = <String>[
  'ma',
  'di',
  'wo',
  'do',
  'vr',
  'za',
  'zo',
];

const List<String> _dutchMonths = <String>[
  'januari',
  'februari',
  'maart',
  'april',
  'mei',
  'juni',
  'juli',
  'augustus',
  'september',
  'oktober',
  'november',
  'december',
];

const List<String> _dutchMonthsShort = <String>[
  'jan',
  'feb',
  'mrt',
  'apr',
  'mei',
  'jun',
  'jul',
  'aug',
  'sep',
  'okt',
  'nov',
  'dec',
];

/// Full Dutch weekday name (e.g. `Vrijdag`).
String dutchWeekday(DateTime dt) => _dutchWeekdays[dt.weekday - 1];

/// Lock screen Dutch date header (e.g. `Vrijdag 11 december`).
String dutchFullDate(DateTime dt) {
  return '${dutchWeekday(dt)} ${dt.day} ${_dutchMonths[dt.month - 1]}';
}

/// Compact iPadOS status bar date (e.g. `vr 11 dec`).
String dutchShortDate(DateTime dt) {
  return '${_dutchWeekdaysShort[dt.weekday - 1]} '
      '${dt.day} ${_dutchMonthsShort[dt.month - 1]}';
}
