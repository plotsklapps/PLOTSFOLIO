import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// App-wide [ScrollBehavior] enabling intuitive drag, swipe, and scroll input
/// across every pointer type (finger, mouse, stylus/pen, trackpad, etc.) on
/// all platforms and browsers, with native iOS-style bouncing physics.
class UniversalScrollBehavior extends MaterialScrollBehavior {
  const UniversalScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

/// Wrapper widget that applies [UniversalScrollBehavior] to its entire
/// subtree so every scrollable and swipe interaction responds naturally to
/// touch, mouse, pen/stylus, and trackpad input.
class UniversalScrollConfiguration extends StatelessWidget {
  const UniversalScrollConfiguration({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const UniversalScrollBehavior(),
      child: child,
    );
  }
}
