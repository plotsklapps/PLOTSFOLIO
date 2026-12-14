import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:plotsfolio/state/analytics.dart';
import 'package:plotsfolio/state/os_state.dart';
import 'package:signals/signals_flutter.dart';

/// Physical Apple device rendered by [DeviceShell].
enum DeviceFormFactor {
  iphoneAir,
  ipadMini8,
}

/// Responsive hardware frame that renders:
/// - an ultra-thin **iPhone Air** on mobile screens (< 700px wide), and
/// - an **iPad mini 8 (always forced landscape)** on tablet/desktop screens
///   (>= 700px wide).
///
/// The side menu has been removed completely so the device itself is the sole
/// focus of the portfolio.
class DeviceShell extends StatelessWidget {
  const DeviceShell({
    required this.builder,
    super.key,
  });

  final Widget Function(BuildContext context, DeviceFormFactor formFactor)
      builder;

  static const double tabletBreakpoint = 700;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.25),
          radius: 1.25,
          colors: <Color>[
            Color(0xFF151925),
            Color(0xFF0A0C12),
            Color(0xFF040508),
          ],
          stops: <double>[0, 0.58, 1],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isIpad = constraints.maxWidth >= tabletBreakpoint;
            setAnalyticsDevice(isIpad ? 'ipad_mini_8' : 'iphone_air');
            final DeviceFormFactor formFactor = isIpad
                ? DeviceFormFactor.ipadMini8
                : DeviceFormFactor.iphoneAir;

            final double outerPad = isIpad ? 28 : 10;

            return Padding(
              padding: EdgeInsets.all(outerPad),
              child: Center(
                child: FittedBox(
                  child: isIpad
                      ? _IpadMini8LandscapeFrame(
                          child: builder(context, formFactor),
                        )
                      : _IphoneAirFrame(
                          child: builder(context, formFactor),
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Ultra-thin polished titanium iPhone Air hardware shell
/// (`393 x 852` display).
class _IphoneAirFrame extends StatelessWidget {
  const _IphoneAirFrame({required this.child});

  final Widget child;

  static const double screenWidth = 393;
  static const double screenHeight = 852;
  static const double bezel = 10;

  @override
  Widget build(BuildContext context) {
    const double bodyWidth = screenWidth + bezel * 2;
    const double bodyHeight = screenHeight + bezel * 2;

    return SizedBox(
      width: bodyWidth + 8,
      height: bodyHeight,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Left hardware buttons: Action button + Volume Up / Down.
          const Positioned(
            left: 1,
            top: 150,
            child: _SideButton(height: 30, isLeft: true),
          ),
          const Positioned(
            left: 1,
            top: 204,
            child: _SideButton(height: 56, isLeft: true),
          ),
          const Positioned(
            left: 1,
            top: 274,
            child: _SideButton(height: 56, isLeft: true),
          ),
          // Right hardware button: Power / Side button.
          const Positioned(
            right: 1,
            top: 222,
            child: _SideButton(height: 82, isLeft: false),
          ),
          // Main ultra-slim titanium chassis.
          Container(
            width: bodyWidth,
            height: bodyHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(58),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFFD9DEE8),
                  Color(0xFF8E95A5),
                  Color(0xFF454B58),
                  Color(0xFFB5BCCB),
                ],
                stops: <double>[0, 0.28, 0.72, 1],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF000000).withValues(alpha: 0.75),
                  blurRadius: 48,
                  spreadRadius: 4,
                  offset: const Offset(0, 22),
                ),
                BoxShadow(
                  color: const Color(0xFF6B77A8).withValues(alpha: 0.14),
                  blurRadius: 28,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.all(2.8),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF06070A),
                borderRadius: BorderRadius.circular(55.5),
              ),
              padding: const EdgeInsets.all(bezel - 2.8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(48),
                child: SizedBox(
                  width: screenWidth,
                  height: screenHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      child,
                      const _HomeIndicatorBar(isIpad: false),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Anodized space-black iPad mini 8 hardware shell — ALWAYS forced landscape
/// (`1133 x 744` logical display dimensions).
class _IpadMini8LandscapeFrame extends StatelessWidget {
  const _IpadMini8LandscapeFrame({required this.child});

  final Widget child;

  static const double screenWidth = 1133;
  static const double screenHeight = 744;
  static const double bezel = 22;

  @override
  Widget build(BuildContext context) {
    const double bodyWidth = screenWidth + bezel * 2;
    const double bodyHeight = screenHeight + bezel * 2;

    return SizedBox(
      width: bodyWidth,
      height: bodyHeight + 8,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Top-edge hardware buttons (volume rocker on left, Touch ID power
          // button on top-right edge, matching landscape iPad mini).
          const Positioned(
            top: 1,
            left: 86,
            child: _TopButton(width: 44),
          ),
          const Positioned(
            top: 1,
            left: 142,
            child: _TopButton(width: 44),
          ),
          const Positioned(
            top: 1,
            right: 84,
            child: _TopButton(width: 62),
          ),
          // Main space-black aluminum chassis.
          Container(
            width: bodyWidth,
            height: bodyHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(38),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFF565B68),
                  Color(0xFF2B2E36),
                  Color(0xFF1C1E24),
                  Color(0xFF474C58),
                ],
                stops: <double>[0, 0.3, 0.75, 1],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF000000).withValues(alpha: 0.78),
                  blurRadius: 64,
                  spreadRadius: 6,
                  offset: const Offset(0, 28),
                ),
                BoxShadow(
                  color: const Color(0xFF586496).withValues(alpha: 0.14),
                  blurRadius: 36,
                  spreadRadius: 2,
                ),
              ],
            ),
            padding: const EdgeInsets.all(3.2),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF050608),
                borderRadius: BorderRadius.circular(35),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  // Subtle landscape front camera dot centered on top bezel.
                  Positioned(
                    top: 6.5,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0D111C),
                        border: Border.all(
                          color: const Color(0xFF232B42),
                          width: 0.9,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 2.8,
                          height: 2.8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF3E528F),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(bezel - 3.2),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        width: screenWidth,
                        height: screenHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            child,
                            const _HomeIndicatorBar(isIpad: true),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({
    required this.height,
    required this.isLeft,
  });

  final double height;
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3.5,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF9EA5B5),
        borderRadius: isLeft
            ? const BorderRadius.horizontal(left: Radius.circular(2))
            : const BorderRadius.horizontal(right: Radius.circular(2)),
      ),
    );
  }
}

class _TopButton extends StatelessWidget {
  const _TopButton({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 3.5,
      decoration: const BoxDecoration(
        color: Color(0xFF4D5260),
        borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
      ),
    );
  }
}

/// Interactive bottom Home Indicator bar; tapping or swiping up when an app is
/// open returns to the Home Screen (just like real iOS/iPadOS).
class _HomeIndicatorBar extends SignalWidget {
  const _HomeIndicatorBar({required this.isIpad});

  final bool isIpad;

  @override
  Widget build(BuildContext context) {
    final bool isLocked = sIsLocked.value;
    final bool hasActiveApp = sActiveApp.value != ActiveOsApp.none;

    // On Lock Screen, the Lock Screen itself renders its own interactive bar.
    if (isLocked) return const SizedBox.shrink();

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: MouseRegion(
        cursor: hasActiveApp
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          supportedDevices: PointerDeviceKind.values.toSet(),
          onTap:
              hasActiveApp ? () => sActiveApp.value = ActiveOsApp.none : null,
          onVerticalDragEnd: hasActiveApp
              ? (DragEndDetails details) {
                  if ((details.primaryVelocity ?? 0) < -120) {
                    sActiveApp.value = ActiveOsApp.none;
                  }
                }
              : null,
          child: SizedBox(
            height: 26,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Container(
                  width: isIpad ? 260 : 136,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xD9FFFFFF),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
