import 'package:flutter/widgets.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:signals/signals_flutter.dart';

/// iOS 26 Calendar-styled widget showing Jeremy's About info as calendar
/// entries (name, dev alias, website, GitHub) alongside today's Alkmaar date.
class CalendarAboutWidget extends SignalWidget {
  const CalendarAboutWidget({
    required this.onTap,
    super.key,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DateTime now = sAlkmaarTime.value;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: LiquidGlass(
          blurSigma: 24,
          tintColor: const Color(0xAD2C2D30),
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Left date column matching the iOS Calendar widget.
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
                        color: Color(0xFF479EFF),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${now.day}',
                      style: const TextStyle(
                        color: Color(0xFFFFFFFF),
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
              // Right column: About details formatted as iOS Calendar events.
              const Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _CalendarEventRow(
                      accent: Color(0xFFFF9F0A),
                      tag: 'NAME',
                      title: 'Jeremy Huchshorn',
                      subtitle: 'Flutter Developer',
                    ),
                    _CalendarEventRow(
                      accent: Color(0xFF0A84FF),
                      tag: 'DEV',
                      title: 'plotsklapps',
                      subtitle: 'Indie app maker',
                    ),
                    _CalendarEventRow(
                      accent: Color(0xFF30D158),
                      tag: 'WEB',
                      title: 'plotsklapps.dev',
                      subtitle: 'Portfolio & web apps',
                    ),
                    _CalendarEventRow(
                      accent: Color(0xFFBF5AF2),
                      tag: 'GIT',
                      title: 'github.com/plotsklapps',
                      subtitle: 'Open source code',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarEventRow extends StatelessWidget {
  const _CalendarEventRow({
    required this.accent,
    required this.tag,
    required this.title,
    required this.subtitle,
  });

  final Color accent;
  final String tag;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 34,
          child: Text(
            tag,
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
            color: accent,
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
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFFFFFF),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0x99FFFFFF),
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
