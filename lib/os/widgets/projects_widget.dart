import 'package:flutter/widgets.dart';
import 'package:plotsfolio/data/portfolio_data.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/os/tap_target.dart';

/// Apple Reminders / To-Do styled Liquid Glass widget showcasing Jeremy's
/// featured projects from [kPortfolioProjects].
class ProjectsTodoWidget extends StatelessWidget {
  const ProjectsTodoWidget({
    required this.onTap,
    super.key,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapTarget(
      onTap: onTap,
      semanticsLabel: 'Projects',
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
                    color: ApplePalette.orange,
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
                children: kPortfolioProjects.map((PortfolioProject project) {
                  return _TodoProjectRow(project: project);
                }).toList(),
              ),
            ),
          ],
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
        // Hollow circular Apple Reminders radio ring.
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
            color: ApplePalette.white,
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
              color: ApplePalette.white60,
              fontSize: 11.5,
            ),
          ),
        ),
      ],
    );
  }
}
