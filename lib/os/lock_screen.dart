import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/os/widgets/ios_lock_clock.dart';
import 'package:plotsfolio/os/widgets/ios_lock_icons.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:signals/signals_flutter.dart';

/// Authentic iOS 26 / iPadOS 26 Lock Screen featuring the tall stretched
/// Liquid Glass clock, owner portfolio notifications, circular Flashlight &
/// Camera quick buttons, and swipe-up / scroll / tap-to-unlock interactions.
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
  bool _flashlightOn = false;

  @override
  void didUpdateWidget(covariant AppleLockScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive && _dragOffsetY != 0) {
      _dragOffsetY = 0;
    }
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    final double next = _dragOffsetY + details.delta.dy;
    setState(() {
      _dragOffsetY = next.clamp(-240.0, 24.0);
    });
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final double velocity = details.primaryVelocity ?? 0;
    if (_dragOffsetY < -85 || velocity < -260) {
      widget.onUnlock();
    } else {
      setState(() => _dragOffsetY = 0);
    }
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (!widget.isActive) return;
    if (event is PointerScrollEvent && event.scrollDelta.dy.abs() > 35) {
      widget.onUnlock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = sAlkmaarTime.value;
    final String deviceLabel = widget.isIpad ? 'iPad mini' : 'iPhone Air';
    final double progress = (-_dragOffsetY / 220).clamp(0.0, 1.0);

    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        supportedDevices: PointerDeviceKind.values.toSet(),
        onVerticalDragUpdate: _handleVerticalDragUpdate,
        onVerticalDragEnd: _handleVerticalDragEnd,
        onVerticalDragCancel: () => setState(() => _dragOffsetY = 0),
        child: AnimatedContainer(
          duration: _dragOffsetY == 0
              ? const Duration(milliseconds: 280)
              : Duration.zero,
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _dragOffsetY, 0),
          child: Opacity(
            opacity: (1 - progress * 0.45).clamp(0.4, 1.0),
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
                              color: Color(0xE6FFFFFF),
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
                          iconBg: const Color(0xFF0A84FF),
                          appName: 'PLOTSKLAPPS PORTFOLIO',
                          timeAgo: 'now',
                          title: 'Jeremy Huchshorn',
                          body: "You're peeking into my $deviceLabel. Swipe up "
                              'or tap to explore my Flutter portfolio.',
                          onTap: widget.onUnlock,
                        ),
                        const SizedBox(height: 10),
                        _LockNotificationCard(
                          icon: CupertinoIcons.chat_bubble_fill,
                          iconBg: const Color(0xFF30D158),
                          appName: 'MESSAGES',
                          timeAgo: 'Alkmaar, NL',
                          title: 'Say hi or check out my apps',
                          body: 'Live Alkmaar weather, AMS clock, Projects '
                              '(GYMPLY, TRDLTOOL, TODAILY) & more inside.',
                          onTap: widget.onUnlock,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: widget.isIpad ? 20 : 20),
                  // Bottom iOS Lock Screen quick-action circles + swipe cue.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      if (!widget.isIpad)
                        _LockGlassCircleButton(
                          isActive: _flashlightOn,
                          onTap: () =>
                              setState(() => _flashlightOn = !_flashlightOn),
                          child: IosFlashlightGlyph(
                            isOn: _flashlightOn,
                            color: _flashlightOn
                                ? const Color(0xFF101218)
                                : const Color(0xFFFFFFFF),
                          ),
                        )
                      else
                        const SizedBox(width: 50),
                      Expanded(
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: widget.onUnlock,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                if (widget.isActive)
                                  const Icon(
                                    CupertinoIcons.chevron_up,
                                    size: 18,
                                    color: Color(0xE6FFFFFF),
                                  )
                                      .animate(
                                        onPlay: (AnimationController c) =>
                                            c.repeat(reverse: true),
                                      )
                                      .moveY(
                                        begin: 2,
                                        end: -4,
                                        duration: 1200.ms,
                                        curve: Curves.easeInOut,
                                      )
                                else
                                  const Icon(
                                    CupertinoIcons.chevron_up,
                                    size: 18,
                                    color: Color(0xE6FFFFFF),
                                  ),
                                const SizedBox(height: 5),
                                const Text(
                                  'Swipe up or tap to unlock',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xE6FFFFFF),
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
                                    color: const Color(0xE6FFFFFF),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (!widget.isIpad)
                        const _LockGlassCircleButton(
                          child: Icon(
                            CupertinoIcons.camera_fill,
                            size: 22,
                            color: Color(0xFFFFFFFF),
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
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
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
                  color: const Color(0xFFFFFFFF),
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
                            color: Color(0x99FFFFFF),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFFFFFFFF),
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
      ),
    );
  }
}

/// Circular iOS 26 Liquid Glass quick-action button (Flashlight / Camera).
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
    final Widget circle = ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? const Color(0xE6FFFFFF)
                : const Color(0x521C1E28),
            border: Border.all(
              color: isActive
                  ? const Color(0xFFFFFFFF)
                  : const Color(0x47FFFFFF),
              width: 1.1,
            ),
            boxShadow: isActive
                ? const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x66FFFFFF),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );

    if (onTap == null) return circle;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: circle,
      ),
    );
  }
}
