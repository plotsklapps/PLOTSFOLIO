import 'package:flutter/widgets.dart';

/// Authentic Apple SF Symbol flashlight silhouette (`flashlight.off.fill` /
/// `flashlight.on.fill`) for the iOS Lock Screen bottom-left quick button.
///
/// Drawn with `CustomPainter` because `CupertinoIcons` does not include a
/// flashlight glyph.
class IosFlashlightGlyph extends StatelessWidget {
  const IosFlashlightGlyph({
    this.size = 22,
    this.color = const Color(0xFFFFFFFF),
    this.isOn = false,
    super.key,
  });

  final double size;
  final Color color;
  final bool isOn;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FlashlightPainter(color: color, isOn: isOn),
      ),
    );
  }
}

class _FlashlightPainter extends CustomPainter {
  const _FlashlightPainter({
    required this.color,
    required this.isOn,
  });

  final Color color;
  final bool isOn;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint fill = Paint()..color = color;

    // Optional light rays when toggled on.
    if (isOn) {
      final Paint ray = Paint()
        ..color = color
        ..strokeWidth = w * 0.075
        ..strokeCap = StrokeCap.round;
      canvas
        ..drawLine(Offset(w * 0.50, h * 0.01), Offset(w * 0.50, h * 0.08), ray)
        ..drawLine(Offset(w * 0.30, h * 0.04), Offset(w * 0.35, h * 0.10), ray)
        ..drawLine(Offset(w * 0.70, h * 0.04), Offset(w * 0.65, h * 0.10), ray);
    }

    final double topOffset = isOn ? h * 0.15 : h * 0.06;

    // Flat top lens bezel.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.28, topOffset, w * 0.72, topOffset + h * 0.095),
        Radius.circular(w * 0.04),
      ),
      fill,
    );

    // Tapered reflector neck + slim cylindrical handle with evenOdd cutout
    // for the recessed power switch.
    final Rect switchRect = Rect.fromCenter(
      center: Offset(w * 0.50, topOffset + h * 0.48),
      width: w * 0.11,
      height: h * 0.21,
    );

    final Path bodyWithCutout = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(w * 0.29, topOffset + h * 0.13)
      ..lineTo(w * 0.71, topOffset + h * 0.13)
      ..lineTo(w * 0.61, topOffset + h * 0.30)
      ..lineTo(w * 0.61, h * 0.90)
      ..quadraticBezierTo(w * 0.61, h * 0.96, w * 0.54, h * 0.96)
      ..lineTo(w * 0.46, h * 0.96)
      ..quadraticBezierTo(w * 0.39, h * 0.96, w * 0.39, h * 0.90)
      ..lineTo(w * 0.39, topOffset + h * 0.30)
      ..close()
      ..addRRect(
        RRect.fromRectAndRadius(switchRect, Radius.circular(w * 0.055)),
      );

    canvas
      ..drawPath(bodyWithCutout, fill)
      // Tiny switch toggle dot inside the recessed cutout.
      ..drawCircle(
        Offset(
          w * 0.50,
          isOn
              ? switchRect.top + switchRect.width * 0.52
              : switchRect.bottom - switchRect.width * 0.52,
        ),
        w * 0.036,
        fill,
      );
  }

  @override
  bool shouldRepaint(covariant _FlashlightPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isOn != isOn;
  }
}
