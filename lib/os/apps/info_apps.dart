import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:plotsfolio/data/portfolio_data.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/apps/app_chrome.dart';
import 'package:plotsfolio/os/tap_target.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:plotsfolio/state/alkmaar_weather.dart';
import 'package:signals/signals_flutter.dart';

/// Expanded About screen opened when tapping the Home Screen Calendar widget.
/// Renders the same [kProfileEntries] data shown on the widget so profile copy
/// stays in one single place.
class IosAboutCalendarApp extends SignalWidget {
  const IosAboutCalendarApp({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  Widget build(BuildContext context) {
    final DateTime now = sAlkmaarTime.value;
    // Skip the first NAME entry because it is featured as the hero title above.
    final Iterable<ProfileEntry> detailEntries = kProfileEntries.skip(1);

    return ColoredBox(
      color: const Color(0xFF111215),
      child: Column(
        children: <Widget>[
          IosAppHeader(
            title: 'About Jeremy',
            isIpad: isIpad,
            accentColor: ApplePalette.blueLight,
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
                    alkmaarFullDate(now).toUpperCase(),
                    style: const TextStyle(
                      color: ApplePalette.blueLight,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    kProfileEntries.first.title,
                    style: const TextStyle(
                      color: ApplePalette.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kProfileEntries.first.detail,
                    style: const TextStyle(
                      color: Color(0xA6FFFFFF),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final ProfileEntry entry in detailEntries) ...<Widget>[
                    _InfoRowCard(
                      accent: entry.accent,
                      label: entry.fullLabel,
                      value: entry.title,
                      detail: entry.detail,
                      onTap: entry.url == null
                          ? null
                          : () {
                              PortfolioLinks.open(entry.url!).ignore();
                            },
                    ),
                    const SizedBox(height: 10),
                  ],
                  _InfoRowCard(
                    accent: ApplePalette.blue,
                    label: 'SOCIALS',
                    value: 'x.com/plotsklapps · @gymply.app',
                    detail: 'Tap to open X profile',
                    onTap: () {
                      PortfolioLinks.open(PortfolioLinks.x).ignore();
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
    return TapTarget(
      onTap: onTap,
      child: Container(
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
                      color: ApplePalette.white50,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      color: ApplePalette.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: ApplePalette.white60,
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
      ),
    );
  }
}

/// Expanded Projects screen opened when tapping the Reminders widget,
/// showcasing full descriptions for every entry in [kPortfolioProjects].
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
            accentColor: ApplePalette.orange,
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
                final PortfolioProject project = kPortfolioProjects[index];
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
                              color: project.accent,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            project.name,
                            style: const TextStyle(
                              color: ApplePalette.white,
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
                              color: project.accent.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              project.status,
                              style: TextStyle(
                                color: project.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        project.tagline,
                        style: const TextStyle(
                          color: ApplePalette.white90,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        project.description,
                        style: const TextStyle(
                          color: ApplePalette.white60,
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

/// Expanded Weather screen opened when tapping the Alkmaar Weather widget.
/// Always reflects Alkmaar, North Holland via [sAlkmaarWeather].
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
            accentColor: ApplePalette.white,
            trailing: TapTarget(
              onTap: () {
                fetchAlkmaarWeather().ignore();
              },
              semanticsLabel: 'Refresh weather',
              child: const Icon(
                CupertinoIcons.arrow_clockwise,
                size: 17,
                color: ApplePalette.white,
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
                          color: ApplePalette.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        '$temp°',
                        style: const TextStyle(
                          color: ApplePalette.white,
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
                            color: ApplePalette.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            weather.conditionLabel,
                            style: const TextStyle(
                              color: ApplePalette.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'H:$maxT°   L:$minT°',
                        style: const TextStyle(
                          color: ApplePalette.white90,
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
                              value: 'North Holland',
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
            color: ApplePalette.white60,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: ApplePalette.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
