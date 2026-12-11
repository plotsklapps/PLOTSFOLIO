import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:signals/signals_flutter.dart';

/// Authentic iOS 26 / iPadOS 26 Lock Screen showing live Alkmaar time,
/// owner portfolio notifications, and both swipe-up AND tap-to-unlock
/// interactions (so mobile visitors never fight their native OS gesture bar).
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
              widget.isIpad ? 56 : 74,
              widget.isIpad ? 56 : 22,
              widget.isIpad ? 20 : 12,
            ),
            child: Column(
              children: <Widget>[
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
                SizedBox(height: widget.isIpad ? 18 : 14),
                // Live Dutch date above clock.
                Text(
                  dutchFullDate(now),
                  style: TextStyle(
                    color: const Color(0xE6FFFFFF),
                    fontSize: widget.isIpad ? 22 : 19,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                // Tall iconic iOS Lock Screen clock.
                Text(
                  formatAlkmaarHm(now),
                  style: TextStyle(
                    color: const Color(0xF5FFFFFF),
                    fontSize: widget.isIpad ? 104 : 84,
                    fontWeight: FontWeight.w600,
                    height: 1.02,
                    letterSpacing: -2.5,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                    shadows: const <Shadow>[
                      Shadow(
                        color: Color(0x55000000),
                        blurRadius: 24,
                        offset: Offset(0, 6),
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
                SizedBox(height: widget.isIpad ? 26 : 24),
                // Bottom quick actions + swipe/tap unlock trigger.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    if (!widget.isIpad)
                      const _LockActionCircle(
                        icon: CupertinoIcons.lightbulb_fill,
                      )
                    else
                      const SizedBox(width: 44),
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
                                  size: 16,
                                  color: Color(0xCCFFFFFF),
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
                                  size: 16,
                                  color: Color(0xCCFFFFFF),
                                ),
                              const SizedBox(height: 2),
                              const Text(
                                'Swipe up or tap to unlock',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xE6FFFFFF),
                                  fontSize: 12.5,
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
                      const _LockActionCircle(icon: CupertinoIcons.camera_fill)
                    else
                      const SizedBox(width: 44),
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
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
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
                        fontSize: 12.5,
                        height: 1.28,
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

class _LockActionCircle extends StatelessWidget {
  const _LockActionCircle({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      borderRadius: 24,
      blurSigma: 18,
      tintColor: const Color(0x551C1E26),
      padding: const EdgeInsets.all(11),
      child: Icon(
        icon,
        size: 19,
        color: const Color(0xE6FFFFFF),
      ),
    );
  }
}
