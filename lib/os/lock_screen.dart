import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:motor/motor.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/os/tap_target.dart';
import 'package:plotsfolio/os/widgets/ios_lock_clock.dart';
import 'package:plotsfolio/os/widgets/ios_lock_icons.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:plotsfolio/state/analytics.dart';
import 'package:signals/signals_flutter.dart';

/// Shared `motor` track for the gentle ping-pong upward chevron pulse on the
/// Lock Screen.
final Track<double> _chevronOffsetTrack = Track<double>(
  const SingleMotionConverter(),
  initial: 2,
  motion: AppleMotions.pulse,
  debugLabel: 'lockChevronPulse',
);

/// Authentic iOS 26 / iPadOS 26 Lock Screen featuring the tall stretched
/// Liquid Glass clock, owner portfolio notifications, circular Flashlight &
/// Camera quick buttons, and swipe-up / scroll / tap-to-unlock interactions.
///
/// Drag spring-back, the pulsing swipe chevron, and the flashlight glass
/// toggle are all powered by `motor`.
class AppleLockScreen extends SignalStatefulWidget {
  const AppleLockScreen({
    required this.isIpad,
    required this.isActive,
    required this.onUnlock,
    super.key,
  });

  final bool isIpad;
  final bool isActive;
  final VoidCallback onUnlock;

  @override
  State<AppleLockScreen> createState() => _AppleLockScreenState();
}

class _AppleLockScreenState extends State<AppleLockScreen> {
  double _dragOffsetY = 0;
  bool _isDragging = false;
  bool _flashlightOn = false;

  @override
  void didUpdateWidget(covariant AppleLockScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset any prior swipe offset when re-locking so the Lock Screen always
    // slides back cleanly into its resting top position.
    if (!oldWidget.isActive && widget.isActive && _dragOffsetY != 0) {
      _dragOffsetY = 0;
      _isDragging = false;
    }
  }

  void _handleVerticalDragStart(DragStartDetails details) {
    setState(() => _isDragging = true);
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    final double next = _dragOffsetY + details.delta.dy;
    setState(() {
      _dragOffsetY = next.clamp(-240.0, 24.0);
    });
  }

  void _triggerUnlock(String method) {
    trackEvent('device_unlock', <String, Object>{'method': method});
    widget.onUnlock();
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final double velocity = details.primaryVelocity ?? 0;
    if (_dragOffsetY < -85 || velocity < -260) {
      _isDragging = false;
      _triggerUnlock('swipe');
    } else {
      setState(() {
        _isDragging = false;
        _dragOffsetY = 0;
      });
    }
  }

  void _handleVerticalDragCancel() {
    setState(() {
      _isDragging = false;
      _dragOffsetY = 0;
    });
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (!widget.isActive) return;
    if (event is PointerScrollEvent && event.scrollDelta.dy.abs() > 35) {
      _triggerUnlock('scroll');
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = sAlkmaarTime.value;
    final String deviceLabel = widget.isIpad ? 'iPad mini' : 'iPhone Air';

    // Track finger/mouse instantly while dragging, or spring smoothly back
    // using Apple's interactive spring when released.
    final Motion dragMotion = _isDragging
        ? const Motion.instant()
        : (widget.isActive ? AppleMotions.interactive : const Motion.instant());

    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        supportedDevices: PointerDeviceKind.values.toSet(),
        onVerticalDragStart: _handleVerticalDragStart,
        onVerticalDragUpdate: _handleVerticalDragUpdate,
        onVerticalDragEnd: _handleVerticalDragEnd,
        onVerticalDragCancel: _handleVerticalDragCancel,
        child: SingleMotionBuilder(
          debugLabel: 'LockScreenDrag',
          value: _dragOffsetY,
          motion: dragMotion,
          builder: (BuildContext context, double offsetY, Widget? child) {
            final double progress = (-offsetY / 220).clamp(0.0, 1.0);
            return Transform.translate(
              offset: Offset(0, offsetY),
              child: Opacity(
                opacity: (1 - progress * 0.45).clamp(0.4, 1.0),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              widget.isIpad ? 56 : 22,
              widget.isIpad ? 44 : 64,
              widget.isIpad ? 56 : 22,
              widget.isIpad ? 18 : 12,
            ),
            child: Column(
              children: <Widget>[
                // Compact English date above clock (matching iOS 26 Lock).
                Text(
                  alkmaarShortDate(now),
                  style: TextStyle(
                    color: const Color(0xF5FFFFFF),
                    fontSize: widget.isIpad ? 20 : 18.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    shadows: const <Shadow>[
                      Shadow(
                        color: Color(0x66000000),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: widget.isIpad ? 8 : 6),
                // Iconic iOS 26 tall Liquid Glass Lock Screen clock.
                Ios26GlassClock(
                  hour: now.hour,
                  minute: now.minute,
                  height: widget.isIpad ? 156 : 196,
                ),
                SizedBox(height: widget.isIpad ? 14 : 16),
                // Subtle owner badge pill.
                LiquidGlass(
                  borderRadius: 16,
                  blurSigma: 16,
                  tintColor: const Color(0x4D1A1D28),
                  borderOpacity: 0.22,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        CupertinoIcons.lock_fill,
                        size: 11.5,
                        color: Color(0xD9FFFFFF),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          "Jeremy's $deviceLabel · Alkmaar, NL",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ApplePalette.white90,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Portfolio hint notifications (tappable to unlock).
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: widget.isIpad ? 460 : double.infinity,
                  ),
                  child: Column(
                    children: <Widget>[
                      _LockNotificationCard(
                        icon: CupertinoIcons.sparkles,
                        iconBg: ApplePalette.blue,
                        appName: 'PLOTSKLAPPS PORTFOLIO',
                        timeAgo: 'now',
                        title: 'Jeremy Huchshorn',
                        body: "You're peeking into my $deviceLabel. Swipe up "
                            'or tap to explore my Flutter portfolio.',
                        onTap: () => _triggerUnlock('notification'),
                      ),
                      const SizedBox(height: 10),
                      _LockNotificationCard(
                        icon: CupertinoIcons.chat_bubble_fill,
                        iconBg: ApplePalette.green,
                        appName: 'MESSAGES',
                        timeAgo: 'Alkmaar, NL',
                        title: 'Say hi or check out my apps',
                        body: 'Live Alkmaar weather, AMS clock, Projects '
                            '(GYMPLY, TRDLTOOL, TODAILY) & more inside.',
                        onTap: () => _triggerUnlock('notification'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Bottom iOS Lock Screen quick-action circles + swipe cue.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    if (!widget.isIpad)
                      _LockGlassCircleButton(
                        isActive: _flashlightOn,
                        onTap: () {
                          final bool next = !_flashlightOn;
                          setState(() => _flashlightOn = next);
                          trackEvent(
                            'flashlight_toggle',
                            <String, Object>{'on': next},
                          );
                        },
                        child: IosFlashlightGlyph(
                          isOn: _flashlightOn,
                          color: _flashlightOn
                              ? const Color(0xFF101218)
                              : ApplePalette.white,
                        ),
                      )
                    else
                      const SizedBox(width: 50),
                    Expanded(
                      child: TapTarget(
                        onTap: () => _triggerUnlock('tap'),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            // Ping-pong spring loop while Lock Screen is active
                            // (stops cleanly when unlocked to save frames).
                            TrackBuilder(
                              debugLabel: 'LockChevronPulse',
                              animations: <TrackAnimation<Object>>[
                                _chevronOffsetTrack(
                                  widget.isActive
                                      ? <TrackStep<double>>[
                                          const TrackStep<double>.loop(
                                            <TrackStep<double>>[
                                              TrackStep<double>.to(-4),
                                              TrackStep<double>.to(2),
                                            ],
                                            mode: LoopMode.pingPong,
                                          ),
                                        ]
                                      : const <TrackStep<double>>[
                                          TrackStep<double>.to(
                                            0,
                                            motion: Motion.instant(),
                                          ),
                                        ],
                                ),
                              ],
                              builder: (
                                BuildContext context,
                                TrackValueReader value,
                                Widget? child,
                              ) {
                                return Transform.translate(
                                  offset: Offset(0, value(_chevronOffsetTrack)),
                                  child: child,
                                );
                              },
                              child: const Icon(
                                CupertinoIcons.chevron_up,
                                size: 18,
                                color: ApplePalette.white90,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Swipe up or tap to unlock',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ApplePalette.white90,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.1,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: widget.isIpad ? 240 : 136,
                              height: 5,
                              decoration: BoxDecoration(
                                color: ApplePalette.white90,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!widget.isIpad)
                      const _LockGlassCircleButton(
                        child: Icon(
                          CupertinoIcons.camera_fill,
                          size: 22,
                          color: ApplePalette.white,
                        ),
                      )
                    else
                      const SizedBox(width: 50),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LockNotificationCard extends StatelessWidget {
  const _LockNotificationCard({
    required this.icon,
    required this.iconBg,
    required this.appName,
    required this.timeAgo,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final String appName;
  final String timeAgo;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapTarget(
      onTap: onTap,
      child: LiquidGlass(
        borderRadius: 20,
        blurSigma: 24,
        tintColor: const Color(0x881F222C),
        borderOpacity: 0.26,
        padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                icon,
                size: 18,
                color: ApplePalette.white,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          appName,
                          style: const TextStyle(
                            color: Color(0xB3FFFFFF),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      Text(
                        timeAgo,
                        style: const TextStyle(
                          color: ApplePalette.white60,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: const TextStyle(
                      color: ApplePalette.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: const TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 12.2,
                      height: 1.26,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular iOS 26 Liquid Glass quick-action button (Flashlight / Camera)
/// animated with a snappy `motor` spring when toggled.
class _LockGlassCircleButton extends StatelessWidget {
  const _LockGlassCircleButton({
    required this.child,
    this.isActive = false,
    this.onTap,
  });

  final Widget child;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TapTarget(
      onTap: onTap,
      child: SingleMotionBuilder(
        debugLabel: 'LockCircleToggle',
        value: isActive ? 1 : 0,
        motion: AppleMotions.press,
        builder: (BuildContext context, double rawT, Widget? iconChild) {
          final double t = rawT.clamp(0, 1);
          final Color fill = Color.lerp(
            const Color(0x521C1E28),
            ApplePalette.white90,
            t,
          )!;
          final Color border = Color.lerp(
            const Color(0x47FFFFFF),
            ApplePalette.white,
            t,
          )!;

          return ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fill,
                  border: Border.all(color: border, width: 1.1),
                  boxShadow: t > 0.05
                      ? <BoxShadow>[
                          BoxShadow(
                            color: ApplePalette.white.withValues(
                              alpha: 0.4 * t,
                            ),
                            blurRadius: 18,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: iconChild,
              ),
            ),
          );
        },
        child: child,
      ),
    );
  }
}
