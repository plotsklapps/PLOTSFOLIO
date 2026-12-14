import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/os/tap_target.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:signals/signals_flutter.dart';

/// Authentic iOS dark analog Clock widget displaying live Netherlands (`AMS`)
/// local time with crisp dial ticks, numerals, and orange sweeping second hand.
class AmsClockWidget extends SignalWidget {
  const AmsClockWidget({
    required this.onTap,
    super.key,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DateTime now = sAlkmaarTime.value;

    return TapTarget(
      onTap: onTap,
      semanticsLabel: 'AMS Clock',
      child: LiquidGlass(
        blurSigma: 22,
        tintColor: const Color(0xC2242528),
        borderOpacity: 0.22,
        padding: const EdgeInsets.all(8),
        child: CustomPaint(
          painter: _AmsClockPainter(time: now),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _AmsClockPainter extends CustomPainter {
  const _AmsClockPainter({required this.time});

  final DateTime time;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width, size.height) / 2;

    // Circular dark clock face.
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0xFF28292D),
    );

    // 60 tick marks around perimeter.
    for (int i = 0; i < 60; i++) {
      final double angle = (i * 6 - 90) * math.pi / 180;
      final bool isHourTick = i % 5 == 0;
      final double outerR = radius * 0.94;
      final double innerR = radius * (isHourTick ? 0.85 : 0.89);

      final Paint tickPaint = Paint()
        ..color =
            isHourTick ? const Color(0xB8FFFFFF) : const Color(0x4DFFFFFF)
        ..strokeWidth = isHourTick ? 1.5 : 0.9
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(
          center.dx + math.cos(angle) * innerR,
          center.dy + math.sin(angle) * innerR,
        ),
        Offset(
          center.dx + math.cos(angle) * outerR,
          center.dy + math.sin(angle) * outerR,
        ),
        tickPaint,
      );
    }

    // Hour numbers 12, 1..11.
    final double numberRadius = radius * 0.69;
    final double fontSize = radius * 0.20;
    for (int hour = 1; hour <= 12; hour++) {
      final double angle = (hour * 30 - 90) * math.pi / 180;
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: '$hour',
          style: TextStyle(
            color: const Color(0xF2FFFFFF),
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            fontFamily: '-apple-system',
            fontFamilyFallback: ApplePalette.systemFontFallback,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final Offset pos = Offset(
        center.dx + math.cos(angle) * numberRadius - tp.width / 2,
        center.dy + math.sin(angle) * numberRadius - tp.height / 2,
      );
      tp.paint(canvas, pos);
    }

    // Centered "AMS" city label just below 12.
    final TextPainter cityTp = TextPainter(
      text: TextSpan(
        text: 'AMS',
        style: TextStyle(
          color: const Color(0x99FFFFFF),
          fontSize: radius * 0.165,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          fontFamily: '-apple-system',
          fontFamilyFallback: ApplePalette.systemFontFallback,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    cityTp.paint(
      canvas,
      Offset(
        center.dx - cityTp.width / 2,
        center.dy - radius * 0.36 - cityTp.height / 2,
      ),
    );

    // Hand angles.
    final double seconds = time.second.toDouble();
    final double minutes = time.minute + seconds / 60.0;
    final double hours = (time.hour % 12) + minutes / 60.0;

    final double hourAngle = (hours * 30 - 90) * math.pi / 180;
    final double minuteAngle = (minutes * 6 - 90) * math.pi / 180;
    final double secondAngle = (seconds * 6 - 90) * math.pi / 180;

    // Hour hand (Apple stem + rounded paddle).
    _drawAppleHand(
      canvas,
      center,
      hourAngle,
      length: radius * 0.50,
      stemLength: radius * 0.14,
      width: radius * 0.085,
    );

    // Minute hand.
    _drawAppleHand(
      canvas,
      center,
      minuteAngle,
      length: radius * 0.78,
      stemLength: radius * 0.14,
      width: radius * 0.072,
    );

    // Center white hub.
    canvas.drawCircle(
      center,
      radius * 0.068,
      Paint()..color = const Color(0xFFFFFFFF),
    );

    // Iconic Apple orange second hand + counterweight tail.
    final Paint secondPaint = Paint()
      ..color = ApplePalette.orange
      ..strokeWidth = math.max(1.2, radius * 0.025)
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(
          center.dx - math.cos(secondAngle) * (radius * 0.18),
          center.dy - math.sin(secondAngle) * (radius * 0.18),
        ),
        Offset(
          center.dx + math.cos(secondAngle) * (radius * 0.88),
          center.dy + math.sin(secondAngle) * (radius * 0.88),
        ),
        secondPaint,
      )
      // Orange pin with dark inner hole.
      ..drawCircle(
        center,
        radius * 0.044,
        Paint()..color = const Color(0xFFFF9F0A),
      )
      ..drawCircle(
        center,
        radius * 0.018,
        Paint()..color = const Color(0xFF28292D),
      );
  }

  void _drawAppleHand(
    Canvas canvas,
    Offset center,
    double angle, {
    required double length,
    required double stemLength,
    required double width,
  }) {
    final Paint stemPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = width * 0.42
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      center,
      Offset(
        center.dx + math.cos(angle) * stemLength,
        center.dy + math.sin(angle) * stemLength,
      ),
      stemPaint,
    );

    final Paint paddlePaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(
        center.dx + math.cos(angle) * stemLength,
        center.dy + math.sin(angle) * stemLength,
      ),
      Offset(
        center.dx + math.cos(angle) * length,
        center.dy + math.sin(angle) * length,
      ),
      paddlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AmsClockPainter oldDelegate) {
    return oldDelegate.time.second != time.second ||
        oldDelegate.time.minute != time.minute ||
        oldDelegate.time.hour != time.hour;
  }
}
