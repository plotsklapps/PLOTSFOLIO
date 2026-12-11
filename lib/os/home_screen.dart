import 'package:flutter/widgets.dart';
import 'package:plotsfolio/os/apple_icons.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/os/widgets/alkmaar_weather_widget.dart';
import 'package:plotsfolio/os/widgets/ams_clock_widget.dart';
import 'package:plotsfolio/os/widgets/calendar_about_widget.dart';
import 'package:plotsfolio/os/widgets/projects_widget.dart';
import 'package:plotsfolio/state/os_state.dart';
import 'package:plotsfolio/utils/utils.dart';

/// Authentic iOS 26 (iPhone Air) and iPadOS 26 (iPad mini 8 landscape) Home
/// Screen with Jeremy's widgets, social icons, and Liquid Glass dock.
class AppleHomeScreen extends StatelessWidget {
  const AppleHomeScreen({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  Widget build(BuildContext context) {
    return isIpad ? _buildIpadHome() : _buildIphoneHome();
  }

  Widget _buildIphoneHome() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 60, 18, 22),
      child: Column(
        children: <Widget>[
          // Top 4x2 Calendar (About Me) widget.
          SizedBox(
            height: 150,
            child: CalendarAboutWidget(
              onTap: () => sActiveApp.value = ActiveOsApp.about,
            ),
          ),
          const SizedBox(height: 14),
          // Middle-top 2x2 pair: AMS Clock + Alkmaar Weather.
          SizedBox(
            height: 158,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: AmsClockWidget(
                    onTap: () => sActiveApp.value = ActiveOsApp.clock,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: AlkmaarWeatherWidget(
                    onTap: () => sActiveApp.value = ActiveOsApp.weather,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Middle-bottom 4x2 Projects (Reminders / To-Do) widget.
          SizedBox(
            height: 152,
            child: ProjectsTodoWidget(
              onTap: () => sActiveApp.value = ActiveOsApp.projects,
            ),
          ),
          const SizedBox(height: 18),
          // Socials row on a 4-column iOS grid.
          Row(
            children: <Widget>[
              Expanded(
                child: AppleAppIcon(
                  kind: AppleIconKind.x,
                  label: 'X',
                  onTap: () {
                    Utils.launchXURL().ignore();
                  },
                ),
              ),
              Expanded(
                child: AppleAppIcon(
                  kind: AppleIconKind.github,
                  label: 'GitHub',
                  onTap: () {
                    Utils.launchGithubURL().ignore();
                  },
                ),
              ),
              Expanded(
                child: AppleAppIcon(
                  kind: AppleIconKind.instagram,
                  label: 'Instagram',
                  onTap: () {
                    Utils.launchInstagramURL().ignore();
                  },
                ),
              ),
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
          const Spacer(),
          // Subtle iOS page indicator pill.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x2EFFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFFFFF),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Liquid Glass 4-icon Dock.
          _buildDock(iconSize: 58, isIpad: false),
        ],
      ),
    );
  }

  Widget _buildIpadHome() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 48, 48, 24),
      child: Column(
        children: <Widget>[
          Expanded(
            child: Center(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Left: Calendar (About) + AMS Clock & Alkmaar Weather.
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SizedBox(
                          height: 196,
                          child: CalendarAboutWidget(
                            onTap: () => sActiveApp.value = ActiveOsApp.about,
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 204,
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: AmsClockWidget(
                                  onTap: () =>
                                      sActiveApp.value = ActiveOsApp.clock,
                                ),
                              ),
                              const SizedBox(width: 22),
                              Expanded(
                                child: AlkmaarWeatherWidget(
                                  onTap: () =>
                                      sActiveApp.value = ActiveOsApp.weather,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 34),
                  // Right canvas: Projects (To-Do) + Social app icons.
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SizedBox(
                          height: 196,
                          child: ProjectsTodoWidget(
                            onTap: () =>
                                sActiveApp.value = ActiveOsApp.projects,
                          ),
                        ),
                        const SizedBox(height: 36),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            AppleAppIcon(
                              kind: AppleIconKind.x,
                              label: 'X',
                              size: 72,
                              onTap: () {
                                Utils.launchXURL().ignore();
                              },
                            ),
                            AppleAppIcon(
                              kind: AppleIconKind.github,
                              label: 'GitHub',
                              size: 72,
                              onTap: () {
                                Utils.launchGithubURL().ignore();
                              },
                            ),
                            AppleAppIcon(
                              kind: AppleIconKind.instagram,
                              label: 'Instagram',
                              size: 72,
                              onTap: () {
                                Utils.launchInstagramURL().ignore();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Floating iPadOS Liquid Glass Dock.
          _buildDock(iconSize: 64, isIpad: true),
        ],
      ),
    );
  }

  Widget _buildDock({required double iconSize, required bool isIpad}) {
    final List<Widget> dockIcons = <Widget>[
      AppleAppIcon(
        kind: AppleIconKind.messages,
        label: 'Messages',
        size: iconSize,
        showLabel: false,
        onTap: () => sActiveApp.value = ActiveOsApp.messages,
      ),
      AppleAppIcon(
        kind: AppleIconKind.notes,
        label: 'Notes',
        size: iconSize,
        showLabel: false,
        onTap: () => sActiveApp.value = ActiveOsApp.notes,
      ),
      AppleAppIcon(
        kind: AppleIconKind.calculator,
        label: 'Calculator',
        size: iconSize,
        showLabel: false,
        onTap: () => sActiveApp.value = ActiveOsApp.calculator,
      ),
      // Photos icon intentionally non-tappable for now.
      AppleAppIcon(
        kind: AppleIconKind.photos,
        label: 'Photos',
        size: iconSize,
        showLabel: false,
      ),
    ];

    if (isIpad) {
      return LiquidGlass(
        borderRadius: 28,
        blurSigma: 26,
        tintColor: const Color(0x66222530),
        borderOpacity: 0.28,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < dockIcons.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 22),
              dockIcons[i],
            ],
          ],
        ),
      );
    }

    return LiquidGlass(
      borderRadius: 30,
      blurSigma: 26,
      tintColor: const Color(0x66222530),
      borderOpacity: 0.28,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: dockIcons,
      ),
    );
  }
}
