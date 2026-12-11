import 'dart:ui';

import 'package:flutter/widgets.dart';

/// iOS 26 Liquid Glass container with Apple continuous superellipse corners,
/// frosted backdrop blur, translucent tint, and a subtle specular rim border.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    required this.child,
    this.borderRadius = 24,
    this.blurSigma = 22,
    this.tintColor = const Color(0x9926282E),
    this.borderOpacity = 0.24,
    this.padding = EdgeInsets.zero,
    this.gradient,
    super.key,
  });

  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color tintColor;
  final double borderOpacity;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final ShapeBorder squircleShape = ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius * 2.1),
    );

    return ClipPath(
      clipper: ShapeBorderClipper(shape: squircleShape),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: CustomPaint(
          foregroundPainter: _SpecularRimPainter(
            shape: squircleShape,
            borderOpacity: borderOpacity,
          ),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: gradient == null ? tintColor : null,
              gradient: gradient,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _SpecularRimPainter extends CustomPainter {
  const _SpecularRimPainter({
    required this.shape,
    required this.borderOpacity,
  });

  final ShapeBorder shape;
  final double borderOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Path path = shape.getOuterPath(rect.deflate(0.6));
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color.fromRGBO(255, 255, 255, borderOpacity * 1.45),
          Color.fromRGBO(255, 255, 255, borderOpacity * 0.35),
          Color.fromRGBO(255, 255, 255, borderOpacity * 0.18),
          Color.fromRGBO(255, 255, 255, borderOpacity * 0.9),
        ],
        stops: const <double>[0, 0.32, 0.68, 1],
      ).createShader(rect);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SpecularRimPainter oldDelegate) {
    return oldDelegate.borderOpacity != borderOpacity ||
        oldDelegate.shape != shape;
  }
}
