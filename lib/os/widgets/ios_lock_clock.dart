import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Authentic iOS 26 tall, stretched Liquid Glass Lock Screen clock (`HH:MM`)
/// painted natively with explicit vector contours (`PathFillType.evenOdd`),
/// translucent frosted glass fill, and crisp specular bevel highlights.
class Ios26GlassClock extends StatelessWidget {
  const Ios26GlassClock({
    required this.hour,
    required this.minute,
    required this.height,
    super.key,
  });

  final int hour;
  final int minute;
  final double height;

  @override
  Widget build(BuildContext context) {
    final String hStr = hour.toString().padLeft(2, '0');
    final String mStr = minute.toString().padLeft(2, '0');
    final double width = height * 1.66;

    return RepaintBoundary(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _Ios26GlassClockPainter(
            d0: int.parse(hStr[0]),
            d1: int.parse(hStr[1]),
            d2: int.parse(mStr[0]),
            d3: int.parse(mStr[1]),
          ),
        ),
      ),
    );
  }
}

class _Ios26GlassClockPainter extends CustomPainter {
  const _Ios26GlassClockPainter({
    required this.d0,
    required this.d1,
    required this.d2,
    required this.d3,
  });

  final int d0;
  final int d1;
  final int d2;
  final int d3;

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height;
    final double digitW = size.width * 0.198;
    final double gap = size.width * 0.026;
    final double colonW = size.width * 0.148;

    final double totalW = digitW * 4 + gap * 2 + colonW;
    final double startX = (size.width - totalW) / 2;

    final double x0 = startX;
    final double x1 = x0 + digitW + gap;
    final double xColon = x1 + digitW + colonW / 2;
    final double x2 = x1 + digitW + colonW;
    final double x3 = x2 + digitW + gap;

    final Path allGlyphs = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(_buildDigitPath(d0, digitW, h), Offset(x0, 0))
      ..addPath(_buildDigitPath(d1, digitW, h), Offset(x1, 0))
      ..addPath(_buildDigitPath(d2, digitW, h), Offset(x2, 0))
      ..addPath(_buildDigitPath(d3, digitW, h), Offset(x3, 0));

    // Floating circular Liquid Glass colon dots between HH and MM.
    final double dotR = digitW * 0.135;
    allGlyphs
      ..addOval(Rect.fromCircle(center: Offset(xColon, h * 0.34), radius: dotR))
      ..addOval(
        Rect.fromCircle(center: Offset(xColon, h * 0.66), radius: dotR),
      );

    final Rect bounds = Offset.zero & size;

    // 1. Soft dark ambient depth shadow behind glass numerals.
    canvas
      ..save()
      ..translate(0, h * 0.024)
      ..drawPath(
        allGlyphs,
        Paint()
          ..color = const Color(0x7304050B)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      )
      ..restore();

    // 2. Translucent frosted Liquid Glass body fill (lavender-silver depth).
    final Paint glassFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xB3D0D5F4),
          Color(0x78929AC8),
          Color(0x636A72A0),
          Color(0xA6D8DDF8),
        ],
        stops: <double>[0, 0.36, 0.68, 1],
      ).createShader(bounds);
    canvas.drawPath(allGlyphs, glassFill);

    // 3. Soft vertical specular sheen across upper and lower edges.
    final Paint innerSheen = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0x52FFFFFF),
          Color(0x14FFFFFF),
          Color(0x00FFFFFF),
          Color(0x3DCBD1FA),
        ],
        stops: <double>[0, 0.25, 0.65, 1],
      ).createShader(bounds);
    canvas.drawPath(allGlyphs, innerSheen);

    // 4. Crisp specular glass rim highlight around outer & inner contours.
    final Paint rimStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.25, h * 0.0075)
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xF2F7F8FF),
          Color(0x8CB8BEE6),
          Color(0x5E858DB8),
          Color(0xD9F2F4FF),
        ],
        stops: <double>[0, 0.35, 0.7, 1],
      ).createShader(bounds);
    canvas.drawPath(allGlyphs, rimStroke);
  }

  /// Constructs a clean, explicit contour (zero boolean ops) for digits `0`–`9`
  /// inside `(0..w, 0..h)` with optical stroke balance and open counters.
  Path _buildDigitPath(int digit, double w, double h) {
    final double t = w * 0.205;
    final double ty = t * 1.06;

    switch (digit) {
      case 0:
        return _digitZero(w, h, t, ty);
      case 1:
        return _digitOne(w, h, t, ty);
      case 2:
        return _digitTwo(w, h, t, ty);
      case 3:
        return _digitThree(w, h, t, ty);
      case 4:
        return _digitFour(w, h, t, ty);
      case 5:
        return _digitFive(w, h, t, ty);
      case 6:
        return _digitSix(w, h, t, ty);
      case 7:
        return _digitSeven(w, h, t, ty);
      case 8:
        return _digitEight(w, h, t, ty);
      case 9:
        return _digitNine(w, h, t, ty);
      default:
        return _digitZero(w, h, t, ty);
    }
  }

  Path _digitZero(double w, double h, double t, double ty) {
    final double r = w * 0.48;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromLTRBR(0, 0, w, h, Radius.circular(r)))
      ..addRRect(
        RRect.fromLTRBR(
          t,
          ty,
          w - t,
          h - ty,
          Radius.circular(math.max(4, r - t)),
        ),
      );
  }

  Path _digitOne(double w, double h, double t, double ty) {
    final double sx = w * 0.54;
    final double beakX = w * 0.14;
    final double beakTopY = h * 0.105;

    return Path()
      ..moveTo(sx, 0)
      ..lineTo(sx + t, 0)
      ..lineTo(sx + t, h)
      ..lineTo(sx, h)
      ..lineTo(sx, ty * 1.25)
      ..lineTo(beakX, beakTopY + ty * 1.02)
      ..lineTo(beakX, beakTopY)
      ..close();
  }

  Path _digitTwo(double w, double h, double t, double ty) {
    return Path()
      ..moveTo(0, h * 0.25)
      // Outer top arch from left hook over top to right side.
      ..cubicTo(0, h * 0.05, w * 0.18, 0, w * 0.50, 0)
      ..cubicTo(w * 0.82, 0, w, h * 0.06, w, h * 0.24)
      // Right (lower-right) edge of diagonal sweep down into inner bottom bar.
      ..cubicTo(w, h * 0.48, w * 0.62, h * 0.66, t * 1.18, h - ty)
      // Flat bottom bar (top-right, bottom-right, bottom-left, left edge).
      ..lineTo(w, h - ty)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..lineTo(0, h - ty * 0.95)
      // Left (upper-left) edge of diagonal sweep back up to inner top arch.
      ..cubicTo(w * 0.40, h * 0.60, w - t, h * 0.43, w - t, h * 0.24)
      // Inner top arch returning cleanly to the left hook.
      ..cubicTo(w - t, h * 0.12, w * 0.74, ty, w * 0.50, ty)
      ..cubicTo(w * 0.26, ty, t, h * 0.12, t, h * 0.25)
      ..close();
  }

  Path _digitThree(double w, double h, double t, double ty) {
    final double midY = h * 0.48;
    return Path()
      ..moveTo(w * 0.04, h * 0.22)
      ..cubicTo(w * 0.04, h * 0.04, w * 0.22, 0, w * 0.50, 0)
      ..cubicTo(w * 0.80, 0, w * 0.96, h * 0.06, w * 0.96, h * 0.23)
      ..cubicTo(w * 0.96, h * 0.37, w * 0.86, midY - h * 0.04, w * 0.68, midY)
      ..cubicTo(w * 0.90, midY + h * 0.04, w, midY + h * 0.12, w, h * 0.75)
      ..cubicTo(w, h * 0.94, w * 0.80, h, w * 0.50, h)
      ..cubicTo(w * 0.18, h, 0, h * 0.94, 0, h * 0.76)
      ..lineTo(t, h * 0.76)
      ..cubicTo(t, h * 0.89, w * 0.26, h - ty, w * 0.50, h - ty)
      ..cubicTo(w * 0.74, h - ty, w - t, h * 0.89, w - t, h * 0.75)
      ..cubicTo(
        w - t,
        midY + h * 0.10,
        w * 0.76,
        midY + ty * 0.48,
        w * 0.38,
        midY + ty * 0.48,
      )
      ..lineTo(w * 0.38, midY - ty * 0.48)
      ..cubicTo(
        w * 0.74,
        midY - ty * 0.48,
        w * 0.96 - t,
        h * 0.36,
        w * 0.96 - t,
        h * 0.23,
      )
      ..cubicTo(w * 0.96 - t, h * 0.11, w * 0.74, ty, w * 0.50, ty)
      ..cubicTo(w * 0.26, ty, w * 0.04 + t, h * 0.11, w * 0.04 + t, h * 0.22)
      ..close();
  }

  Path _digitFour(double w, double h, double t, double ty) {
    final double sx = w * 0.62;
    final double barY = h * 0.70;
    final double diagHorizT = t * 1.12;
    final double innerTopY = barY * (diagHorizT / sx);

    return Path()
      ..fillType = PathFillType.evenOdd
      // Outer silhouette.
      ..moveTo(sx, 0)
      ..lineTo(sx + t, 0)
      ..lineTo(sx + t, barY)
      ..lineTo(w, barY)
      ..lineTo(w, barY + ty)
      ..lineTo(sx + t, barY + ty)
      ..lineTo(sx + t, h)
      ..lineTo(sx, h)
      ..lineTo(sx, barY + ty)
      ..lineTo(0, barY + ty)
      ..lineTo(0, barY)
      ..close()
      // Crisp triangular counter hole.
      ..moveTo(sx, innerTopY)
      ..lineTo(sx, barY)
      ..lineTo(diagHorizT, barY)
      ..close();
  }

  Path _digitFive(double w, double h, double t, double ty) {
    final double leftX = w * 0.05;
    return Path()
      ..moveTo(leftX, 0)
      ..lineTo(w * 0.94, 0)
      ..lineTo(w * 0.94, ty)
      ..lineTo(leftX + t, ty)
      ..lineTo(leftX + t, h * 0.40)
      ..cubicTo(w * 0.34, h * 0.34, w * 0.70, h * 0.34, w * 0.87, h * 0.43)
      ..cubicTo(w, h * 0.50, w, h * 0.60, w, h * 0.70)
      ..cubicTo(w, h * 0.92, w * 0.82, h, w * 0.50, h)
      ..cubicTo(w * 0.18, h, 0, h * 0.92, 0, h * 0.76)
      ..lineTo(t, h * 0.76)
      ..cubicTo(t, h * 0.88, w * 0.26, h - ty, w * 0.50, h - ty)
      ..cubicTo(w * 0.74, h - ty, w - t, h * 0.88, w - t, h * 0.70)
      ..cubicTo(w - t, h * 0.51, w * 0.76, h * 0.42, w * 0.50, h * 0.42)
      ..cubicTo(w * 0.30, h * 0.42, w * 0.16, h * 0.46, leftX, h * 0.50)
      ..close();
  }

  Path _digitSix(double w, double h, double t, double ty) {
    final double bowlTop = h * 0.38;
    final double innerR = math.max(4, (w - t * 2) * 0.48);

    return Path()
      ..fillType = PathFillType.evenOdd
      // Outer open-top contour.
      ..moveTo(w - t, h * 0.22)
      ..lineTo(w, h * 0.22)
      ..cubicTo(w, h * 0.05, w * 0.80, 0, w * 0.50, 0)
      ..cubicTo(w * 0.18, 0, 0, h * 0.07, 0, h * 0.28)
      ..lineTo(0, h * 0.74)
      ..cubicTo(0, h * 0.94, w * 0.18, h, w * 0.50, h)
      ..cubicTo(w * 0.82, h, w, h * 0.94, w, h * 0.74)
      ..lineTo(w, h * 0.64)
      ..cubicTo(w, h * 0.44, w * 0.80, bowlTop, w * 0.52, bowlTop)
      ..cubicTo(w * 0.32, bowlTop, w * 0.18, h * 0.42, t, h * 0.47)
      ..lineTo(t, h * 0.27)
      ..cubicTo(t, h * 0.12, w * 0.26, ty, w * 0.50, ty)
      ..cubicTo(w * 0.74, ty, w - t, h * 0.12, w - t, h * 0.22)
      ..close()
      // Crisp lower-bowl counter hole.
      ..addRRect(
        RRect.fromLTRBR(
          t,
          bowlTop + ty,
          w - t,
          h - ty,
          Radius.circular(innerR),
        ),
      );
  }

  Path _digitSeven(double w, double h, double t, double ty) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, ty)
      ..lineTo(w * 0.44, h)
      ..lineTo(w * 0.44 - t, h)
      ..lineTo(w - t * 1.15, ty)
      ..lineTo(0, ty)
      ..close();
  }

  Path _digitEight(double w, double h, double t, double ty) {
    final double midY = h * 0.48;
    final double upperR = math.max(4, (w * 0.94 - t * 2) * 0.48);
    final double lowerR = math.max(4, (w - t * 2) * 0.48);

    return Path()
      ..fillType = PathFillType.evenOdd
      // Outer waisted hourglass silhouette.
      ..moveTo(w * 0.03, h * 0.22)
      ..cubicTo(w * 0.03, h * 0.05, w * 0.20, 0, w * 0.50, 0)
      ..cubicTo(w * 0.80, 0, w * 0.97, h * 0.05, w * 0.97, h * 0.22)
      ..cubicTo(w * 0.97, h * 0.37, w * 0.89, midY - h * 0.04, w * 0.80, midY)
      ..cubicTo(w * 0.93, midY + h * 0.04, w, midY + h * 0.12, w, h * 0.74)
      ..cubicTo(w, h * 0.94, w * 0.82, h, w * 0.50, h)
      ..cubicTo(w * 0.18, h, 0, h * 0.94, 0, h * 0.74)
      ..cubicTo(0, midY + h * 0.12, w * 0.07, midY + h * 0.04, w * 0.20, midY)
      ..cubicTo(
        w * 0.11,
        midY - h * 0.04,
        w * 0.03,
        h * 0.37,
        w * 0.03,
        h * 0.22,
      )
      ..close()
      // Upper counter hole.
      ..addRRect(
        RRect.fromLTRBR(
          w * 0.03 + t,
          ty,
          w * 0.97 - t,
          midY - ty * 0.46,
          Radius.circular(upperR),
        ),
      )
      // Lower counter hole.
      ..addRRect(
        RRect.fromLTRBR(
          t,
          midY + ty * 0.48,
          w - t,
          h - ty,
          Radius.circular(lowerR),
        ),
      );
  }

  Path _digitNine(double w, double h, double t, double ty) {
    final Path six = _digitSix(w, h, t, ty);
    final Matrix4 rot = Matrix4.identity()
      ..translateByDouble(w, h, 0, 1)
      ..rotateZ(math.pi);
    return six.transform(rot.storage)..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldRepaint(covariant _Ios26GlassClockPainter oldDelegate) {
    return oldDelegate.d0 != d0 ||
        oldDelegate.d1 != d1 ||
        oldDelegate.d2 != d2 ||
        oldDelegate.d3 != d3;
  }
}
