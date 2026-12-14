import 'package:flutter/widgets.dart';
import 'package:plotsfolio/data/portfolio_data.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/os/tap_target.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:signals/signals_flutter.dart';

/// iOS 26 Calendar-styled Home Screen widget presenting Jeremy's About info
/// as calendar rows (sourced from [kProfileEntries]) beside today's live
/// Alkmaar weekday and day number.
class CalendarAboutWidget extends SignalWidget {
  const CalendarAboutWidget({
    required this.onTap,
    super.key,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DateTime now = sAlkmaarTime.value;

    return TapTarget(
      onTap: onTap,
      semanticsLabel: 'About Jeremy',
      child: LiquidGlass(
        blurSigma: 24,
        tintColor: const Color(0xAD2C2D30),
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Left date column mimicking Apple's native Calendar widget.
            SizedBox(
              width: 82,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    alkmaarWeekday(now),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ApplePalette.blueLight,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${now.day}',
                    style: const TextStyle(
                      color: ApplePalette.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w300,
                      height: 1.05,
                      letterSpacing: -1,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'ABOUT ME',
                    style: TextStyle(
                      color: Color(0x88FFFFFF),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const Text(
                    'Alkmaar, NL',
                    style: TextStyle(
                      color: Color(0xB3FFFFFF),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Right column: Shared profile entries styled as calendar events.
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: kProfileEntries.map((ProfileEntry entry) {
                  return _CalendarEventRow(entry: entry);
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarEventRow extends StatelessWidget {
  const _CalendarEventRow({required this.entry});

  final ProfileEntry entry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 34,
          child: Text(
            entry.shortTag,
            style: const TextStyle(
              color: Color(0x88FFFFFF),
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Container(
          width: 3,
          height: 24,
          decoration: BoxDecoration(
            color: entry.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                entry.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ApplePalette.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
              Text(
                entry.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ApplePalette.white60,
                  fontSize: 10.5,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
