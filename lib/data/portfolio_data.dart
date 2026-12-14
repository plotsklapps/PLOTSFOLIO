import 'package:flutter/widgets.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/state/analytics.dart';
import 'package:url_launcher/url_launcher.dart';

/// Single source of truth for external profile and social links.
abstract final class PortfolioLinks {
  static const String emailAddress = 'hello@plotsklapps.dev';
  static final Uri x = Uri.parse('https://x.com/plotsklapps');
  static final Uri github = Uri.parse('https://github.com/plotsklapps');
  static final Uri instagram = Uri.parse('https://instagram.com/gymply.app');

  /// Opens [uri] in an external browser tab/app and logs the click event.
  static Future<void> open(Uri uri) async {
    trackEvent(
      'external_link_click',
      <String, Object>{'url': uri.toString()},
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// One row of personal/developer info displayed both inside the Home Screen
/// Calendar ("About Me") widget and in the full-screen About Jeremy view.
class ProfileEntry {
  const ProfileEntry({
    required this.shortTag,
    required this.fullLabel,
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.accent,
    this.url,
  });

  /// Compact 3–4 letter label shown next to the color bar on the Home widget.
  final String shortTag;

  /// Descriptive section label shown in the expanded About Jeremy screen.
  final String fullLabel;

  final String title;
  final String subtitle;
  final String detail;
  final Color accent;

  /// Optional external URL launched when tapped in the expanded About view.
  final Uri? url;
}

/// Shared profile entries for Jeremy Huchshorn (`plotsklapps`).
final List<ProfileEntry> kProfileEntries = <ProfileEntry>[
  const ProfileEntry(
    shortTag: 'NAME',
    fullLabel: 'NAME',
    title: 'Jeremy Huchshorn',
    subtitle: 'Flutter Developer',
    detail: 'Indie Flutter & Dart Developer · Alkmaar, The Netherlands',
    accent: ApplePalette.orange,
  ),
  const ProfileEntry(
    shortTag: 'DEV',
    fullLabel: 'DEVELOPER ALIAS',
    title: 'plotsklapps',
    subtitle: 'Indie app maker',
    detail: 'Crafting fast, focused Flutter apps & web tools',
    accent: ApplePalette.blue,
  ),
  const ProfileEntry(
    shortTag: 'WEB',
    fullLabel: 'WEBSITE',
    title: 'plotsklapps.dev',
    subtitle: 'Portfolio & web apps',
    detail: 'Interactive iOS/iPadOS Flutter Web portfolio',
    accent: ApplePalette.green,
  ),
  ProfileEntry(
    shortTag: 'GIT',
    fullLabel: 'GITHUB',
    title: 'github.com/plotsklapps',
    subtitle: 'Open source code',
    detail: 'Tap to open repositories',
    accent: ApplePalette.purple,
    url: PortfolioLinks.github,
  ),
];

/// Metadata for each featured portfolio project shown in the Reminders-style
/// Projects widget and the expanded Projects detail view.
class PortfolioProject {
  const PortfolioProject({
    required this.name,
    required this.tagline,
    required this.description,
    required this.accent,
    required this.status,
  });

  final String name;
  final String tagline;
  final String description;
  final Color accent;
  final String status;
}

/// Featured apps and tools built by Jeremy (`plotsklapps`).
const List<PortfolioProject> kPortfolioProjects = <PortfolioProject>[
  PortfolioProject(
    name: 'GYMPLY',
    tagline: 'Clean workout & gym tracker',
    description: 'A focused, distraction-free fitness companion built in '
        'Flutter for logging sets, tracking progress, and staying consistent '
        'in the gym. Follow @gymply.app on Instagram.',
    accent: ApplePalette.orange,
    status: 'Active',
  ),
  PortfolioProject(
    name: 'TRDLTOOL',
    tagline: 'Smart everyday utility app',
    description: 'A lightweight, fast utility built with Flutter & Dart to '
        'streamline repetitive daily workflows with zero clutter.',
    accent: ApplePalette.blue,
    status: 'In Progress',
  ),
  PortfolioProject(
    name: 'TODAILY',
    tagline: 'Minimal daily tasks & habits',
    description: 'A crisp daily to-do and habit tracker designed around calm '
        'focus — finish what matters today without overwhelming backlogs.',
    accent: ApplePalette.green,
    status: 'Shipped',
  ),
  PortfolioProject(
    name: 'PLOTSKLAPPS',
    tagline: 'Indie Flutter studio & portfolio',
    description: 'My personal brand, open-source experiments, and interactive '
        'web portfolio crafted in native Flutter & Dart from Alkmaar, NL.',
    accent: ApplePalette.purple,
    status: 'Live',
  ),
];
