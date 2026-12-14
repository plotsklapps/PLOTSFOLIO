import 'package:flutter/widgets.dart';
import 'package:plotsfolio/data/portfolio_data.dart';
import 'package:plotsfolio/os/apple_icons.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/os/widgets/alkmaar_weather_widget.dart';
import 'package:plotsfolio/os/widgets/ams_clock_widget.dart';
import 'package:plotsfolio/os/widgets/calendar_about_widget.dart';
import 'package:plotsfolio/os/widgets/projects_widget.dart';
import 'package:plotsfolio/state/os_state.dart';

/// Authentic iOS 26 (iPhone Air) and iPadOS 26 (iPad mini 8 landscape) Home
/// Screen displaying Jeremy's live widgets, social icons, and Liquid Glass
/// dock. Both form factors share the exact same widgets and app actions.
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

  /// Compact 4-column iPhone Air vertical layout.
  Widget _buildIphoneHome() {
    final List<Widget> socialIcons = _buildSocialIcons(iconSize: 60);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 60, 18, 22),
      child: Column(
        children: <Widget>[
          // Row 1: Full-width Calendar ("About Me") widget.
          SizedBox(
            height: 150,
            child: CalendarAboutWidget(
              onTap: () => sActiveApp.value = ActiveOsApp.about,
            ),
          ),
          const SizedBox(height: 14),
          // Row 2: Side-by-side AMS analog clock and Alkmaar weather widgets.
          SizedBox(
            height: 158,
            child: _buildClockAndWeatherRow(gap: 14),
          ),
          const SizedBox(height: 14),
          // Row 3: Full-width Projects (Reminders / To-Do) widget.
          SizedBox(
            height: 152,
            child: ProjectsTodoWidget(
              onTap: () => sActiveApp.value = ActiveOsApp.projects,
            ),
          ),
          const SizedBox(height: 18),
          // Row 4: Social icons aligned to a standard 4-column iOS grid.
          Row(
            children: <Widget>[
              for (final Widget icon in socialIcons) Expanded(child: icon),
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
          const Spacer(),
          // Subtle iOS Home Screen page indicator pill.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x2EFFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: ApplePalette.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildDock(iconSize: 58, isIpad: false),
        ],
      ),
    );
  }

  /// Two-column landscape iPad mini 8 layout with floating iPadOS Dock.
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
                  // Left half: Calendar (About) above AMS Clock + Weather.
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
                          child: _buildClockAndWeatherRow(gap: 22),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 34),
                  // Right half: Projects widget above social app icons.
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
                          children: _buildSocialIcons(iconSize: 72),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildDock(iconSize: 64, isIpad: true),
        ],
      ),
    );
  }

  /// Shared 2x2 pair for the live Netherlands clock and Alkmaar weather card.
  Widget _buildClockAndWeatherRow({required double gap}) {
    return Row(
      children: <Widget>[
        Expanded(
          child: AmsClockWidget(
            onTap: () => sActiveApp.value = ActiveOsApp.clock,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: AlkmaarWeatherWidget(
            onTap: () => sActiveApp.value = ActiveOsApp.weather,
          ),
        ),
      ],
    );
  }

  /// Shared external social link icons used on both iPhone Air and iPad mini.
  List<Widget> _buildSocialIcons({required double iconSize}) {
    return <Widget>[
      AppleAppIcon(
        kind: AppleIconKind.x,
        label: 'X',
        size: iconSize,
        onTap: () {
          PortfolioLinks.open(PortfolioLinks.x).ignore();
        },
      ),
      AppleAppIcon(
        kind: AppleIconKind.github,
        label: 'GitHub',
        size: iconSize,
        onTap: () {
          PortfolioLinks.open(PortfolioLinks.github).ignore();
        },
      ),
      AppleAppIcon(
        kind: AppleIconKind.instagram,
        label: 'Instagram',
        size: iconSize,
        onTap: () {
          PortfolioLinks.open(PortfolioLinks.instagram).ignore();
        },
      ),
    ];
  }

  /// Shared Liquid Glass Dock holding the four core Apple-style mini-apps.
  /// Photos is intentionally rendered without an `onTap` handler for now.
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
      AppleAppIcon(
        kind: AppleIconKind.photos,
        label: 'Photos',
        size: iconSize,
        showLabel: false,
      ),
    ];

    // On iPadOS the dock floats as a compact centered pill; on iOS it spans
    // the full bottom width with evenly distributed icons.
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
