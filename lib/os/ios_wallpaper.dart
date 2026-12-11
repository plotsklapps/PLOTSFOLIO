import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Native Flutter recreation of the glossy dark indigo/lavender wave wallpaper
/// seen on iOS 26 / iPhone Air.
class IosWallpaper extends StatelessWidget {
  const IosWallpaper({
    this.dimmed = false,
    super.key,
  });

  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          CustomPaint(
            painter: _IosWaveWallpaperPainter(),
            isComplex: true,
          ),
          if (dimmed)
            const ColoredBox(
              color: Color(0x33000000),
            ),
        ],
      ),
    );
  }
}

class _IosWaveWallpaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;

    // Deep dark midnight indigo base.
    final Paint basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0xFF0A0D18),
          Color(0xFF15192B),
          Color(0xFF1F233A),
          Color(0xFF0B0E1A),
        ],
        stops: <double>[0, 0.35, 0.72, 1],
      ).createShader(bounds);
    canvas.drawRect(bounds, basePaint);

    // Ambient soft violet/slate glow behind upper-left fold.
    final Paint glowTop = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.45, -0.58),
        radius: 0.95,
        colors: <Color>[
          const Color(0xFF565E8A).withValues(alpha: 0.55),
          const Color(0xFF282D4A).withValues(alpha: 0.25),
          const Color(0x00000000),
        ],
      ).createShader(bounds);
    canvas.drawRect(bounds, glowTop);

    // Ambient luminous sheen along right-center sweep.
    final Paint glowRight = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.75, 0.12),
        radius: 0.95,
        colors: <Color>[
          const Color(0xFF7C83B5).withValues(alpha: 0.42),
          const Color(0xFF343A5E).withValues(alpha: 0.2),
          const Color(0x00000000),
        ],
      ).createShader(bounds);
    canvas.drawRect(bounds, glowRight);

    // Sculpted glossy ribbon 1 (upper sweeping curve).
    final Path ribbon1 = Path()
      ..moveTo(-size.width * 0.1, size.height * 0.08)
      ..cubicTo(
        size.width * 0.55,
        -size.height * 0.04,
        size.width * 0.72,
        size.height * 0.30,
        size.width * 0.22,
        size.height * 0.42,
      )
      ..cubicTo(
        -size.width * 0.15,
        size.height * 0.50,
        size.width * 0.35,
        size.height * 0.58,
        size.width * 1.1,
        size.height * 0.36,
      )
      ..lineTo(size.width * 1.1, size.height * 0.18)
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.36,
        size.width * 0.45,
        size.height * 0.02,
        -size.width * 0.1,
        -size.height * 0.05,
      )
      ..close();

    final Paint ribbon1Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          const Color(0xFF42486F).withValues(alpha: 0.78),
          const Color(0xFF171B30).withValues(alpha: 0.90),
          const Color(0xFF606794).withValues(alpha: 0.52),
        ],
      ).createShader(bounds);
    canvas.drawPath(ribbon1, ribbon1Paint);

    // Sculpted glossy ribbon 2 (central flowing S-wave).
    final Path ribbon2 = Path()
      ..moveTo(-size.width * 0.15, size.height * 0.46)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.26,
        size.width * 0.88,
        size.height * 0.30,
        size.width * 1.15,
        size.height * 0.54,
      )
      ..lineTo(size.width * 1.15, size.height * 0.88)
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.62,
        size.width * 0.24,
        size.height * 0.64,
        -size.width * 0.15,
        size.height * 0.84,
      )
      ..close();

    final Paint ribbon2Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: <Color>[
          const Color(0xFF7D85B2).withValues(alpha: 0.45),
          const Color(0xFF232842).withValues(alpha: 0.88),
          const Color(0xFF0E1120).withValues(alpha: 0.95),
          const Color(0xFF4A507B).withValues(alpha: 0.45),
        ],
      ).createShader(bounds);
    canvas.drawPath(ribbon2, ribbon2Paint);

    // Sculpted glossy ribbon 3 (lower deep obsidian-indigo fold).
    final Path ribbon3 = Path()
      ..moveTo(-size.width * 0.1, size.height * 0.92)
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.56,
        size.width * 0.68,
        size.height * 0.66,
        size.width * 1.1,
        size.height * 0.48,
      )
      ..lineTo(size.width * 1.1, size.height * 1.05)
      ..lineTo(-size.width * 0.1, size.height * 1.05)
      ..close();

    final Paint ribbon3Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          const Color(0xFF394066).withValues(alpha: 0.58),
          const Color(0xFF141829).withValues(alpha: 0.94),
          const Color(0xFF0A0D18).withValues(alpha: 0.98),
        ],
      ).createShader(bounds);
    canvas.drawPath(ribbon3, ribbon3Paint);

    // Crisp specular edge highlights reminiscent of sculpted glass waves.
    _drawSpecularCurve(
      canvas,
      size,
      Path()
        ..moveTo(size.width * 0.42, -size.height * 0.02)
        ..cubicTo(
          size.width * 0.68,
          size.height * 0.18,
          size.width * 0.48,
          size.height * 0.34,
          size.width * 0.16,
          size.height * 0.40,
        ),
      strokeWidth: math.max(1.5, size.shortestSide * 0.005),
      alpha: 0.34,
    );

    _drawSpecularCurve(
      canvas,
      size,
      Path()
        ..moveTo(-size.width * 0.05, size.height * 0.45)
        ..cubicTo(
          size.width * 0.38,
          size.height * 0.25,
          size.width * 0.85,
          size.height * 0.34,
          size.width * 1.08,
          size.height * 0.54,
        ),
      strokeWidth: math.max(2, size.shortestSide * 0.007),
      alpha: 0.42,
    );

    _drawSpecularCurve(
      canvas,
      size,
      Path()
        ..moveTo(-size.width * 0.05, size.height * 0.88)
        ..cubicTo(
          size.width * 0.25,
          size.height * 0.56,
          size.width * 0.72,
          size.height * 0.68,
          size.width * 1.08,
          size.height * 0.48,
        ),
      strokeWidth: math.max(1.5, size.shortestSide * 0.005),
      alpha: 0.30,
    );

    // Soft vignette to keep status bar and dock legible.
    final Paint vignette = Paint()
      ..shader = RadialGradient(
        radius: 1.15,
        colors: <Color>[
          const Color(0x00000000),
          const Color(0xFF04060C).withValues(alpha: 0.45),
        ],
      ).createShader(bounds);
    canvas.drawRect(bounds, vignette);
  }

  void _drawSpecularCurve(
    Canvas canvas,
    Size size,
    Path path, {
    required double strokeWidth,
    required double alpha,
  }) {
    final Paint glowStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
      ..color = const Color(0xFFBCC4F2).withValues(alpha: alpha * 0.6);
    canvas.drawPath(path, glowStroke);

    final Paint sharpStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: <Color>[
          const Color(0x00FFFFFF),
          const Color(0xFFE6EAFF).withValues(alpha: alpha),
          const Color(0x00FFFFFF),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, sharpStroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
