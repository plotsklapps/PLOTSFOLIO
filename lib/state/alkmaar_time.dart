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

/// Formats `HH:mm` using 24-hour notation (e.g. `16:36`).
String formatAlkmaarHm(DateTime dt) {
  final String h = dt.hour.toString().padLeft(2, '0');
  final String m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _monthsShort = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Full English weekday name (e.g. `Friday`).
String alkmaarWeekday(DateTime dt) => _weekdays[dt.weekday - 1];

/// Lock screen & Calendar English date header (e.g. `Friday, December 11`).
String alkmaarFullDate(DateTime dt) {
  return '${alkmaarWeekday(dt)}, ${_months[dt.month - 1]} ${dt.day}';
}

/// Compact iPadOS status bar date (e.g. `Fri Dec 11`).
String alkmaarShortDate(DateTime dt) {
  return '${_weekdaysShort[dt.weekday - 1]} '
      '${_monthsShort[dt.month - 1]} ${dt.day}';
}
