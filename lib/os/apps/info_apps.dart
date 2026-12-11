import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:plotsfolio/os/apps/app_chrome.dart';
import 'package:plotsfolio/os/widgets/projects_widget.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:plotsfolio/state/alkmaar_weather.dart';
import 'package:plotsfolio/utils/utils.dart';
import 'package:signals/signals_flutter.dart';

/// Detail view opened when tapping the Calendar (About Me) widget.
class IosAboutCalendarApp extends SignalWidget {
  const IosAboutCalendarApp({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  Widget build(BuildContext context) {
    final DateTime now = sAlkmaarTime.value;

    return ColoredBox(
      color: const Color(0xFF111215),
      child: Column(
        children: <Widget>[
          IosAppHeader(
            title: 'About Jeremy',
            isIpad: isIpad,
            accentColor: const Color(0xFF479EFF),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isIpad ? 96 : 18,
                6,
                isIpad ? 96 : 18,
                36,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    dutchFullDate(now).toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF479EFF),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Jeremy Huchshorn',
                    style: TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Indie Flutter & Dart Developer · Alkmaar, The Netherlands',
                    style: TextStyle(
                      color: Color(0xA6FFFFFF),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _InfoRowCard(
                    accent: Color(0xFFFF9F0A),
                    label: 'DEVELOPER ALIAS',
                    value: 'plotsklapps',
                    detail: 'Crafting fast, focused Flutter apps & web tools',
                  ),
                  const SizedBox(height: 10),
                  const _InfoRowCard(
                    accent: Color(0xFF30D158),
                    label: 'WEBSITE',
                    value: 'plotsklapps.nl',
                    detail: 'Interactive iOS/iPadOS Flutter Web portfolio',
                  ),
                  const SizedBox(height: 10),
                  _InfoRowCard(
                    accent: const Color(0xFFBF5AF2),
                    label: 'GITHUB',
                    value: 'github.com/plotsklapps',
                    detail: 'Tap to open repositories',
                    onTap: () {
                      Utils.launchGithubURL().ignore();
                    },
                  ),
                  const SizedBox(height: 10),
                  _InfoRowCard(
                    accent: const Color(0xFF0A84FF),
                    label: 'SOCIALS',
                    value: 'x.com/plotsklapps · @gymply.app',
                    detail: 'Tap to open X profile',
                    onTap: () {
                      Utils.launchXURL().ignore();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRowCard extends StatelessWidget {
  const _InfoRowCard({
    required this.accent,
    required this.label,
    required this.value,
    required this.detail,
    this.onTap,
  });

  final Color accent;
  final String label;
  final String value;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1D22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x16FFFFFF)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 4,
            height: 44,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0x80FFFFFF),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFFFFFFFF),
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  detail,
                  style: const TextStyle(
                    color: Color(0x99FFFFFF),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(
              CupertinoIcons.arrow_up_right_square,
              size: 16,
              color: Color(0x88FFFFFF),
            ),
        ],
      ),
    );

    if (onTap == null) return card;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: card),
    );
  }
}

/// Detail view opened when tapping the Projects (Reminders) widget.
class IosProjectsApp extends StatelessWidget {
  const IosProjectsApp({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF111215),
      child: Column(
        children: <Widget>[
          IosAppHeader(
            title: 'Projects',
            isIpad: isIpad,
            accentColor: const Color(0xFFFF9F0A),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(
                isIpad ? 96 : 18,
                8,
                isIpad ? 96 : 18,
                36,
              ),
              itemCount: kPortfolioProjects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) {
                final PortfolioProject p = kPortfolioProjects[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1D22),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0x18FFFFFF)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.accent,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            p.name,
                            style: const TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: p.accent.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              p.status,
                              style: TextStyle(
                                color: p.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.tagline,
                        style: const TextStyle(
                          color: Color(0xE6FFFFFF),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.description,
                        style: const TextStyle(
                          color: Color(0x99FFFFFF),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Detail view opened when tapping the Alkmaar Weather widget.
class IosAlkmaarWeatherApp extends SignalWidget {
  const IosAlkmaarWeatherApp({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  Widget build(BuildContext context) {
    final AlkmaarWeather weather = sAlkmaarWeather.value;
    final int temp = weather.temperature.round();
    final int maxT = weather.tempMax.round();
    final int minT = weather.tempMin.round();
    final int wind = weather.windSpeedKmh.round();

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF3E567C),
            Color(0xFF5A6885),
            Color(0xFF8C7E82),
          ],
        ),
      ),
      child: Column(
        children: <Widget>[
          IosAppHeader(
            title: 'Weather',
            isIpad: isIpad,
            accentColor: const Color(0xFFFFFFFF),
            trailing: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  fetchAlkmaarWeather().ignore();
                },
                child: const Icon(
                  CupertinoIcons.arrow_clockwise,
                  size: 17,
                  color: Color(0xFFFFFFFF),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Text(
                        "JEREMY'S LOCATION",
                        style: TextStyle(
                          color: Color(0xB3FFFFFF),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Alkmaar',
                        style: TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 34,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        '$temp°',
                        style: const TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 88,
                          fontWeight: FontWeight.w200,
                          height: 1.05,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            weather.icon,
                            size: 18,
                            color: const Color(0xFFFFFFFF),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            weather.conditionLabel,
                            style: const TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Max:$maxT°   Min:$minT°',
                        style: const TextStyle(
                          color: Color(0xE6FFFFFF),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x33000000),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0x2BFFFFFF)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: <Widget>[
                            _WeatherStat(
                              icon: CupertinoIcons.wind,
                              label: 'Wind',
                              value: '$wind km/h',
                            ),
                            const _WeatherStat(
                              icon: CupertinoIcons.map_pin_ellipse,
                              label: 'Region',
                              value: 'Noord-Holland',
                            ),
                            _WeatherStat(
                              icon: CupertinoIcons.dot_radiowaves_left_right,
                              label: 'Source',
                              value: weather.isLive ? 'Live' : 'Cached',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherStat extends StatelessWidget {
  const _WeatherStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, size: 16, color: const Color(0xCCFFFFFF)),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            color: Color(0x99FFFFFF),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFFFFFFF),
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
