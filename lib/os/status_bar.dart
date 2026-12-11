import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:plotsfolio/state/battery_state.dart';
import 'package:plotsfolio/state/os_state.dart';
import 'package:signals/signals_flutter.dart';

/// Authentic iOS 26 (iPhone Air with Dynamic Island) and iPadOS 26
/// (iPad mini 8 landscape) status bar, always showing Alkmaar local time.
class AppleStatusBar extends SignalWidget {
  const AppleStatusBar({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  Widget build(BuildContext context) {
    final DateTime now = sAlkmaarTime.value;
    final bool isLocked = sIsLocked.value;
    final ActiveOsApp activeApp = sActiveApp.value;
    final int batteryLevel = sBatteryLevel.value;
    final bool isCharging = sIsCharging.value;
    final String timeText = formatAlkmaarHm(now);

    if (isIpad) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(26, 10, 26, 4),
        child: Row(
          children: <Widget>[
            Text(
              timeText,
              style: const TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              alkmaarShortDate(now),
              style: const TextStyle(
                color: Color(0xE6FFFFFF),
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              CupertinoIcons.location_fill,
              size: 11,
              color: Color(0xE6FFFFFF),
            ),
            const Spacer(),
            if (!isLocked)
              _LockButton(
                onTap: () {
                  sActiveApp.value = ActiveOsApp.none;
                  sIsLocked.value = true;
                },
              ),
            const SizedBox(width: 12),
            const _WifiGlyph(size: 15),
            const SizedBox(width: 8),
            Text(
              '$batteryLevel%',
              style: const TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 5),
            _BatteryPill(
              level: batteryLevel,
              isCharging: isCharging,
              showNumberInside: false,
            ),
          ],
        ),
      );
    }

    // iPhone Air status bar with centered Dynamic Island.
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 12, 22, 0),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  timeText,
                  style: const TextStyle(
                    color: Color(0xFFFFFFFF),
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  CupertinoIcons.location_fill,
                  size: 11.5,
                  color: Color(0xFFFFFFFF),
                ),
                const Spacer(),
                const _CellularBarsGlyph(),
                const SizedBox(width: 6),
                const _WifiGlyph(size: 15),
                const SizedBox(width: 6),
                _BatteryPill(
                  level: batteryLevel,
                  isCharging: isCharging,
                  showNumberInside: true,
                ),
              ],
            ),
            // Centered iPhone Air Dynamic Island capsule.
            _DynamicIsland(
              isLocked: isLocked,
              hasActiveApp: activeApp != ActiveOsApp.none,
              onTap: () {
                if (!isLocked) {
                  sActiveApp.value = ActiveOsApp.none;
                  sIsLocked.value = true;
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DynamicIsland extends StatelessWidget {
  const _DynamicIsland({
    required this.isLocked,
    required this.hasActiveApp,
    required this.onTap,
  });

  final bool isLocked;
  final bool hasActiveApp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: isLocked ? SystemMouseCursors.basic : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 116,
          height: 31,
          decoration: BoxDecoration(
            color: const Color(0xFF000000),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0x1FFFFFFF),
              width: 0.6,
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(
            children: <Widget>[
              if (isLocked)
                const Icon(
                  CupertinoIcons.lock_fill,
                  size: 11,
                  color: Color(0xCCFFFFFF),
                )
              else if (hasActiveApp)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF30D158),
                    shape: BoxShape.circle,
                  ),
                )
              else
                const SizedBox(width: 6),
              const Spacer(),
              // Front TrueDepth lens glint.
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0B0E18),
                  border: Border.all(
                    color: const Color(0xFF1F2740),
                    width: 1.1,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 3.5,
                    height: 3.5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF35488A),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LockButton extends StatelessWidget {
  const _LockButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0x26FFFFFF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                CupertinoIcons.lock_fill,
                size: 10.5,
                color: Color(0xE6FFFFFF),
              ),
              SizedBox(width: 4),
              Text(
                'Lock',
                style: TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CellularBarsGlyph extends StatelessWidget {
  const _CellularBarsGlyph();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 17,
      height: 11,
      child: CustomPaint(painter: _CellularBarsPainter()),
    );
  }
}

class _CellularBarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const List<double> heights = <double>[0.36, 0.56, 0.78, 1];
    final double barW = size.width / 5.8;
    final double gap = (size.width - barW * 4) / 3;

    for (int i = 0; i < 4; i++) {
      final double h = size.height * heights[i];
      final double x = i * (barW + gap);
      final Paint paint = Paint()
        ..color = i < 3 ? const Color(0xFFFFFFFF) : const Color(0x66FFFFFF);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h, barW, h),
          const Radius.circular(1.2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WifiGlyph extends StatelessWidget {
  const _WifiGlyph({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      CupertinoIcons.wifi,
      size: size,
      color: const Color(0xFFFFFFFF),
    );
  }
}

class _BatteryPill extends StatelessWidget {
  const _BatteryPill({
    required this.level,
    required this.isCharging,
    required this.showNumberInside,
  });

  final int level;
  final bool isCharging;
  final bool showNumberInside;

  @override
  Widget build(BuildContext context) {
    final Color fillColor = isCharging
        ? const Color(0xFF30D158)
        : level <= 20
            ? const Color(0xFFFF453A)
            : const Color(0xFFFFFFFF);
    final Color textColor =
        isCharging || level <= 20
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF0A0C12);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 28,
          height: 13.5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: const Color(0x73FFFFFF),
              width: 1.1,
            ),
            color: const Color(0x33FFFFFF),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: <Widget>[
              FractionallySizedBox(
                widthFactor: (level / 100).clamp(0.15, 1),
                heightFactor: 1,
                child: ColoredBox(color: fillColor),
              ),
              if (showNumberInside)
                Center(
                  child: Text(
                    '$level',
                    style: TextStyle(
                      color: textColor,
                      fontSize: level == 100 ? 8.5 : 9.5,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 1.5),
        Container(
          width: 1.8,
          height: 4.5,
          decoration: const BoxDecoration(
            color: Color(0x88FFFFFF),
            borderRadius: BorderRadius.horizontal(right: Radius.circular(1.5)),
          ),
        ),
      ],
    );
  }
}
