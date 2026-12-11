import 'package:flutter/widgets.dart';
import 'package:plotsfolio/os/liquid_glass.dart';

/// Metadata for each featured portfolio project shown in the Reminders-style
/// Projects widget and detail view.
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

const List<PortfolioProject> kPortfolioProjects = <PortfolioProject>[
  PortfolioProject(
    name: 'GYMPLY',
    tagline: 'Clean workout & gym tracker',
    description: 'A focused, distraction-free fitness companion built in '
        'Flutter for logging sets, tracking progress, and staying consistent '
        'in the gym. Follow @gymply.app on Instagram.',
    accent: Color(0xFFFF9F0A),
    status: 'Active',
  ),
  PortfolioProject(
    name: 'TRDLTOOL',
    tagline: 'Smart everyday utility app',
    description: 'A lightweight, fast utility built with Flutter & Dart to '
        'streamline repetitive daily workflows with zero clutter.',
    accent: Color(0xFF0A84FF),
    status: 'In Progress',
  ),
  PortfolioProject(
    name: 'TODAILY',
    tagline: 'Minimal daily tasks & habits',
    description: 'A crisp daily to-do and habit tracker designed around calm '
        'focus — finish what matters today without overwhelming backlogs.',
    accent: Color(0xFF30D158),
    status: 'Shipped',
  ),
  PortfolioProject(
    name: 'PLOTSKLAPPS',
    tagline: 'Indie Flutter studio & portfolio',
    description: 'My personal brand, open-source experiments, and interactive '
        'web portfolio crafted in native Flutter & Dart from Alkmaar, NL.',
    accent: Color(0xFFBF5AF2),
    status: 'Live',
  ),
];

/// Apple Reminders / To-Do styled Liquid Glass widget showcasing Jeremy's
/// four flagship projects: GYMPLY, TRDLTOOL, TODAILY, and PLOTSKLAPPS.
class ProjectsTodoWidget extends StatelessWidget {
  const ProjectsTodoWidget({
    required this.onTap,
    super.key,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: LiquidGlass(
          blurSigma: 24,
          tintColor: const Color(0xAD24262B),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Text(
                    'Projects',
                    style: TextStyle(
                      color: Color(0xFFFF9F0A),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${kPortfolioProjects.length}',
                    style: const TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: kPortfolioProjects.map((PortfolioProject p) {
                    return _TodoProjectRow(project: p);
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodoProjectRow extends StatelessWidget {
  const _TodoProjectRow({required this.project});

  final PortfolioProject project;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        // Authentic Apple Reminders hollow ring bullet.
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: project.accent,
              width: 1.8,
            ),
          ),
          child: Center(
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: project.accent.withValues(alpha: 0.35),
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          project.name,
          style: const TextStyle(
            color: Color(0xFFFFFFFF),
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            project.tagline,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0x99FFFFFF),
              fontSize: 11.5,
            ),
          ),
        ),
      ],
    );
  }
}
