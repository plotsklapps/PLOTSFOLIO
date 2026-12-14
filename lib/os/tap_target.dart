import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Reusable interactive wrapper that keeps pointer feedback consistent across
/// desktop, tablet, and mobile browsers:
/// - Shows a pointer (click) cursor on hover when [onTap] is provided.
/// - Accepts every [PointerDeviceKind] (touch, mouse, pen/stylus, trackpad).
/// - Exposes an optional semantic button label for accessibility and tests.
class TapTarget extends StatelessWidget {
  const TapTarget({
    required this.child,
    this.onTap,
    this.semanticsLabel,
    this.behavior = HitTestBehavior.opaque,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final HitTestBehavior behavior;

  @override
  Widget build(BuildContext context) {
    final Widget content = semanticsLabel != null
        ? Semantics(
            button: onTap != null,
            label: semanticsLabel,
            child: child,
          )
        : child;

    if (onTap == null) return content;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: behavior,
        supportedDevices: PointerDeviceKind.values.toSet(),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
