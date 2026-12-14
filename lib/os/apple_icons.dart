import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:motor/motor.dart';
import 'package:plotsfolio/os/apple_palette.dart';

/// Supported handcrafted Apple-style app icons.
enum AppleIconKind {
  messages,
  calculator,
  notes,
  photos,
  x,
  github,
  instagram,
}

/// Interactive (or non-interactive, e.g. Photos) Apple squircle icon with
/// optional label underneath and authentic iOS spring press feedback.
class AppleAppIcon extends StatefulWidget {
  const AppleAppIcon({
    required this.kind,
    required this.label,
    this.size = 60,
    this.showLabel = true,
    this.onTap,
    super.key,
  });

  final AppleIconKind kind;
  final String label;
  final double size;
  final bool showLabel;
  final VoidCallback? onTap;

  @override
  State<AppleAppIcon> createState() => _AppleAppIconState();
}

class _AppleAppIconState extends State<AppleAppIcon> {
  bool _pressed = false;

  bool get _isInteractive => widget.onTap != null;

  @override
  Widget build(BuildContext context) {
    // Tactile Apple spring press feedback driven by `motor`.
    final Widget squircle = SingleMotionBuilder(
      debugLabel: 'AppIconPress',
      value: _pressed ? 0.90 : 1,
      motion: AppleMotions.press,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.34),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: ContinuousRectangleBorder(
                borderRadius: BorderRadius.circular(widget.size * 0.46),
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                _buildArtwork(widget.kind, widget.size),
                // Subtle glass highlight across top edge of every icon.
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        const Color(0xFFFFFFFF).withValues(alpha: 0.22),
                        const Color(0x00FFFFFF),
                      ],
                      stops: const <double>[0, 0.32],
                    ),
                  ),
                ),
                if (_pressed)
                  const ColoredBox(
                    color: Color(0x28000000),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        squircle,
        if (widget.showLabel) ...<Widget>[
          const SizedBox(height: 5),
          Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xF2FFFFFF),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.1,
              shadows: <Shadow>[
                Shadow(
                  color: Color(0xAA000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ],
      ],
    );

    if (!_isInteractive) {
      return Semantics(
        label: widget.label,
        child: content,
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: Semantics(
          button: true,
          label: widget.label,
          child: content,
        ),
      ),
    );
  }

  Widget _buildArtwork(AppleIconKind kind, double s) {
    switch (kind) {
      case AppleIconKind.messages:
        return _MessagesIconArt(size: s);
      case AppleIconKind.calculator:
        return _CalculatorIconArt(size: s);
      case AppleIconKind.notes:
        return _NotesIconArt(size: s);
      case AppleIconKind.photos:
        return _PhotosIconArt(size: s);
      case AppleIconKind.x:
        return _XIconArt(size: s);
      case AppleIconKind.github:
        return _GitHubIconArt(size: s);
      case AppleIconKind.instagram:
        return _InstagramIconArt(size: s);
    }
  }
}

class _MessagesIconArt extends StatelessWidget {
  const _MessagesIconArt({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF66F47E),
            Color(0xFF2AD34E),
          ],
        ),
      ),
      child: CustomPaint(painter: _SpeechBubblePainter()),
    );
  }
}

class _SpeechBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = const Color(0xFFF6FFF8);
    final Offset center = Offset(size.width * 0.5, size.height * 0.48);
    final Rect oval = Rect.fromCenter(
      center: center,
      width: size.width * 0.68,
      height: size.height * 0.54,
    );
    canvas.drawOval(oval, paint);

    // Classic bottom-left iMessage speech tail.
    final Path tail = Path()
      ..moveTo(size.width * 0.34, size.height * 0.67)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.78,
        size.width * 0.18,
        size.height * 0.78,
      )
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.79,
        size.width * 0.46,
        size.height * 0.72,
      )
      ..close();
    canvas.drawPath(tail, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CalculatorIconArt extends StatelessWidget {
  const _CalculatorIconArt({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF36383E),
            Color(0xFF1A1B1F),
          ],
        ),
      ),
      child: CustomPaint(painter: _CalculatorGlyphPainter()),
    );
  }
}

class _CalculatorGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double pad = size.width * 0.14;
    final double displayH = size.height * 0.22;

    // Subtle dark LCD display bar at top.
    final RRect display = RRect.fromRectAndRadius(
      Rect.fromLTWH(pad, pad * 0.9, size.width - pad * 2, displayH),
      Radius.circular(size.width * 0.08),
    );
    canvas.drawRRect(display, Paint()..color = const Color(0xFF101114));

    // Mini numeric readout dots in display.
    final Paint readout = Paint()..color = const Color(0xB3FFFFFF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.54,
          pad * 0.9 + displayH * 0.36,
          size.width * 0.26,
          displayH * 0.28,
        ),
        Radius.circular(size.width * 0.04),
      ),
      readout,
    );

    // 3x3 circular button grid + orange operators on right column.
    final double gridTop = pad * 1.15 + displayH;
    final double gridW = size.width - pad * 2;
    final double gridH = size.height - gridTop - pad * 0.9;
    final double cellW = gridW / 3;
    final double cellH = gridH / 3;
    final double radius = math.min(cellW, cellH) * 0.36;

    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        final Offset c = Offset(
          pad + cellW * (col + 0.5),
          gridTop + cellH * (row + 0.5),
        );
        final Color color;
        if (col == 2) {
          color = const Color(0xFFFF9F0A);
        } else if (row == 0) {
          color = const Color(0xFFA5A5AA);
        } else {
          color = const Color(0xFF54565C);
        }
        canvas.drawCircle(c, radius, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NotesIconArt extends StatelessWidget {
  const _NotesIconArt({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _NotesGlyphPainter());
  }
}

class _NotesGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Crisp paper body.
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF9F9FB),
    );

    // Classic Apple Notes warm yellow top header.
    final double headerH = size.height * 0.30;
    final Paint headerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0xFFFFDA44),
          Color(0xFFF6BA16),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, headerH));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, headerH), headerPaint);

    // Subtle tear-off perforation dots right under the yellow header.
    final Paint dotPaint = Paint()..color = const Color(0x33000000);
    const int dots = 12;
    for (int i = 0; i < dots; i++) {
      final double dx = size.width * ((i + 0.5) / dots);
      canvas.drawCircle(
        Offset(dx, headerH + size.height * 0.045),
        size.width * 0.014,
        dotPaint,
      );
    }

    // Horizontal ruled lines.
    final Paint linePaint = Paint()
      ..color = const Color(0xFFD5D6DC)
      ..strokeWidth = math.max(1, size.height * 0.018);
    for (int i = 1; i <= 3; i++) {
      final double y = headerH + size.height * (0.19 * i);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PhotosIconArt extends StatelessWidget {
  const _PhotosIconArt({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFFBFBFD),
      child: CustomPaint(painter: _PhotosPinwheelPainter()),
    );
  }
}

class _PhotosPinwheelPainter extends CustomPainter {
  static const List<Color> _petalColors = <Color>[
    Color(0xFFFF9500),
    Color(0xFFFFCC00),
    Color(0xFF8CE22D),
    Color(0xFF34C759),
    Color(0xFF32ADE6),
    Color(0xFF5856D6),
    Color(0xFFAF52DE),
    Color(0xFFFF3B30),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double petalW = size.width * 0.22;
    final double petalH = size.height * 0.36;
    final double offsetY = size.height * 0.21;

    canvas
      ..save()
      ..translate(center.dx, center.dy);
    for (int i = 0; i < _petalColors.length; i++) {
      canvas
        ..save()
        ..rotate((math.pi * 2 / _petalColors.length) * i);
      final RRect petal = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -offsetY),
          width: petalW,
          height: petalH,
        ),
        Radius.circular(petalW / 2),
      );
      final Paint paint = Paint()
        ..color = _petalColors[i].withValues(alpha: 0.84)
        ..blendMode = BlendMode.multiply;
      canvas
        ..drawRRect(petal, paint)
        ..restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _XIconArt extends StatelessWidget {
  const _XIconArt({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF22242A),
            Color(0xFF07080A),
          ],
        ),
      ),
      child: CustomPaint(painter: _XGlyphPainter()),
    );
  }
}

class _XGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Stylized X mark (diagonal ribbon + cross stroke).
    final Path ribbon = Path()
      ..moveTo(w * 0.22, h * 0.22)
      ..lineTo(w * 0.38, h * 0.22)
      ..lineTo(w * 0.78, h * 0.78)
      ..lineTo(w * 0.62, h * 0.78)
      ..close();
    canvas.drawPath(ribbon, Paint()..color = const Color(0xFFFFFFFF));

    final Path innerCut = Path()
      ..moveTo(w * 0.275, h * 0.265)
      ..lineTo(w * 0.34, h * 0.265)
      ..lineTo(w * 0.725, h * 0.735)
      ..lineTo(w * 0.66, h * 0.735)
      ..close();
    canvas.drawPath(innerCut, Paint()..color = const Color(0xFF101216));

    final Paint crossPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(
      Offset(w * 0.72, h * 0.24),
      Offset(w * 0.26, h * 0.76),
      crossPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GitHubIconArt extends StatelessWidget {
  const _GitHubIconArt({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF333945),
            Color(0xFF16191F),
          ],
        ),
      ),
      child: CustomPaint(painter: _GitHubGlyphPainter()),
    );
  }
}

class _GitHubGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint white = Paint()..color = const Color(0xFFF6F8FA);

    // Clean cat-head silhouette + git branch accent.
    final Path head = Path()
      ..moveTo(w * 0.32, h * 0.35)
      // Left ear
      ..quadraticBezierTo(w * 0.27, h * 0.20, w * 0.39, h * 0.27)
      // Top crown
      ..quadraticBezierTo(w * 0.50, h * 0.24, w * 0.61, h * 0.27)
      // Right ear
      ..quadraticBezierTo(w * 0.73, h * 0.20, w * 0.68, h * 0.35)
      // Right cheek
      ..cubicTo(w * 0.77, h * 0.46, w * 0.74, h * 0.64, w * 0.59, h * 0.68)
      // Shoulders / base
      ..quadraticBezierTo(w * 0.62, h * 0.73, w * 0.61, h * 0.84)
      ..lineTo(w * 0.39, h * 0.84)
      ..quadraticBezierTo(w * 0.38, h * 0.73, w * 0.41, h * 0.68)
      // Left cheek
      ..cubicTo(w * 0.26, h * 0.64, w * 0.23, h * 0.46, w * 0.32, h * 0.35)
      ..close();
    canvas.drawPath(head, white);

    // Subtle tail sweep on left.
    final Paint tailPaint = Paint()
      ..color = const Color(0xFFF6F8FA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round;
    final Path tail = Path()
      ..moveTo(w * 0.40, h * 0.75)
      ..cubicTo(w * 0.28, h * 0.76, w * 0.27, h * 0.68, w * 0.21, h * 0.66);
    canvas.drawPath(tail, tailPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _InstagramIconArt extends StatelessWidget {
  const _InstagramIconArt({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.55, 0.95),
          radius: 1.45,
          colors: <Color>[
            Color(0xFFFFD859),
            Color(0xFFFF7A30),
            Color(0xFFDD2A7B),
            Color(0xFF8134AF),
            Color(0xFF515BD4),
          ],
          stops: <double>[0, 0.24, 0.52, 0.78, 1],
        ),
      ),
      child: CustomPaint(painter: _InstagramGlyphPainter()),
    );
  }
}

class _InstagramGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double stroke = w * 0.072;

    final Paint strokePaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    // Rounded camera frame, center lens circle, and top-right flash dot.
    final RRect frame = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.5),
        width: w * 0.56,
        height: h * 0.56,
      ),
      Radius.circular(w * 0.16),
    );
    canvas
      ..drawRRect(frame, strokePaint)
      ..drawCircle(
        Offset(w * 0.5, h * 0.5),
        w * 0.135,
        strokePaint,
      )
      ..drawCircle(
        Offset(w * 0.655, h * 0.345),
        w * 0.038,
        Paint()..color = const Color(0xFFFFFFFF),
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
