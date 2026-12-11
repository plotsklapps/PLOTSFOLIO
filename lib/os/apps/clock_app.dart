import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plotsfolio/os/apps/app_chrome.dart';
import 'package:plotsfolio/state/alkmaar_time.dart';
import 'package:plotsfolio/state/os_state.dart';
import 'package:signals/signals_flutter.dart';

enum _ClockTab {
  alarms,
  timers,
}

/// Authentic iOS dark-mode Clock app with:
/// - **Alarms** tab: Jeremy's personal daily alarms (toggleable) + ability to
///   add a custom alarm.
/// - **Timers** tab: functional Apple countdown timer with wheel picker,
///   circular orange progress ring, pause/resume/cancel, and silent completion.
class IosClockApp extends SignalStatefulWidget {
  const IosClockApp({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  State<IosClockApp> createState() => _IosClockAppState();
}

class _IosClockAppState extends State<IosClockApp> {
  static const Color _clockOrange = Color(0xFFFF9F0A);

  _ClockTab _tab = _ClockTab.alarms;
  bool _showingAddAlarm = false;

  // Add-alarm draft state.
  int _draftHour = 10;
  int _draftMinute = 0;
  final TextEditingController _labelController = TextEditingController();

  // Countdown timer state (silent on completion).
  int _pickedHours = 0;
  int _pickedMinutes = 1;
  int _pickedSeconds = 0;
  int _totalSeconds = 0;
  int _remainingSeconds = 0;
  bool _timerRunning = false;
  bool _timerPaused = false;
  bool _timerFinished = false;
  Timer? _countdownTimer;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _labelController.dispose();
    super.dispose();
  }

  void _toggleAlarm(String id, bool value) {
    sAlarms.value = sAlarms.value.map((ClockAlarm a) {
      if (a.id != id) return a;
      return a.copyWith(enabled: value);
    }).toList();
  }

  void _openAddAlarmSheet() {
    final DateTime now = sAlkmaarTime.value;
    setState(() {
      _draftHour = now.hour;
      _draftMinute = now.minute;
      _labelController.clear();
      _showingAddAlarm = true;
    });
  }

  void _saveNewAlarm() {
    final String label = _labelController.text.trim().isEmpty
        ? 'Alarm'
        : _labelController.text.trim();
    final ClockAlarm created = ClockAlarm(
      id: 'alarm_${DateTime.now().millisecondsSinceEpoch}',
      hour: _draftHour,
      minute: _draftMinute,
      label: label,
      repeatLabel: 'Custom',
      enabled: true,
    );
    final List<ClockAlarm> next = <ClockAlarm>[...sAlarms.value, created]
      ..sort((ClockAlarm a, ClockAlarm b) {
        final int aMin = a.hour * 60 + a.minute;
        final int bMin = b.hour * 60 + b.minute;
        return aMin.compareTo(bMin);
      });
    sAlarms.value = next;
    setState(() => _showingAddAlarm = false);
  }

  void _startTimer({int? overrideSeconds}) {
    final int seconds = overrideSeconds ??
        (_pickedHours * 3600 + _pickedMinutes * 60 + _pickedSeconds);
    if (seconds <= 0) return;

    _countdownTimer?.cancel();
    setState(() {
      _totalSeconds = seconds;
      _remainingSeconds = seconds;
      _timerRunning = true;
      _timerPaused = false;
      _timerFinished = false;
    });
    _startTicker();
  }

  void _startTicker() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        _countdownTimer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _timerRunning = false;
          _timerPaused = false;
          _timerFinished = true;
        });
      } else {
        setState(() => _remainingSeconds -= 1);
      }
    });
  }

  void _togglePauseTimer() {
    if (_timerPaused) {
      setState(() {
        _timerPaused = false;
        _timerRunning = true;
      });
      _startTicker();
    } else {
      _countdownTimer?.cancel();
      setState(() {
        _timerPaused = true;
        _timerRunning = false;
      });
    }
  }

  void _cancelTimer() {
    _countdownTimer?.cancel();
    setState(() {
      _timerRunning = false;
      _timerPaused = false;
      _timerFinished = false;
      _remainingSeconds = 0;
      _totalSeconds = 0;
    });
  }

  String _formatDuration(int totalSec) {
    final int h = totalSec ~/ 3600;
    final int m = (totalSec % 3600) ~/ 60;
    final int s = totalSec % 60;
    final String mm = m.toString().padLeft(2, '0');
    final String ss = s.toString().padLeft(2, '0');
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:$mm:$ss';
    }
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final List<ClockAlarm> alarms = sAlarms.value;
    final DateTime now = sAlkmaarTime.value;

    return ColoredBox(
      color: const Color(0xFF000000),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Column(
            children: <Widget>[
              IosAppHeader(
                title: _tab == _ClockTab.alarms ? 'Alarms' : 'Timers',
                isIpad: widget.isIpad,
                accentColor: _clockOrange,
                trailing: _tab == _ClockTab.alarms
                    ? MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: _openAddAlarmSheet,
                          child: const Icon(
                            CupertinoIcons.plus,
                            size: 22,
                            color: _clockOrange,
                          ),
                        ),
                      )
                    : null,
              ),
              Expanded(
                child: _tab == _ClockTab.alarms
                    ? _buildAlarmsView(alarms)
                    : _buildTimersView(now),
              ),
              _buildTabBar(),
            ],
          ),
          if (_showingAddAlarm) _buildAddAlarmModal(),
        ],
      ),
    );
  }

  Widget _buildAlarmsView(List<ClockAlarm> alarms) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: widget.isIpad ? 680 : double.infinity,
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
          children: <Widget>[
            const Text(
              'Alarms',
              style: TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 32,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              children: <Widget>[
                Icon(
                  CupertinoIcons.bed_double_fill,
                  size: 16,
                  color: Color(0xB3FFFFFF),
                ),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    "Jeremy's Schedule · Alkmaar, NL",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xCCFFFFFF),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(color: Color(0x22FFFFFF), height: 1),
            ...alarms.map((ClockAlarm alarm) {
              return Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                alarm.formattedTime,
                                style: TextStyle(
                                  color: alarm.enabled
                                      ? const Color(0xFFFFFFFF)
                                      : const Color(0x73FFFFFF),
                                  fontSize: 44,
                                  fontWeight: FontWeight.w300,
                                  height: 1.05,
                                  letterSpacing: -1.4,
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${alarm.label}, ${alarm.repeatLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: alarm.enabled
                                      ? const Color(0xE6FFFFFF)
                                      : const Color(0x66FFFFFF),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        CupertinoSwitch(
                          value: alarm.enabled,
                          activeTrackColor: const Color(0xFF30D158),
                          inactiveTrackColor: const Color(0xFF39393D),
                          onChanged: (bool v) => _toggleAlarm(alarm.id, v),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Color(0x22FFFFFF), height: 1),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTimersView(DateTime alkmaarNow) {
    final bool hasActiveSession =
        _timerRunning || _timerPaused || _timerFinished;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: widget.isIpad ? 500 : double.infinity,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
          child: Column(
            children: <Widget>[
              if (!hasActiveSession) ...<Widget>[
                const SizedBox(height: 8),
                SizedBox(
                  height: 196,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _TimerWheelColumn(
                          maxValue: 23,
                          unitLabel: 'hr',
                          initialValue: _pickedHours,
                          onChanged: (int v) =>
                              setState(() => _pickedHours = v),
                        ),
                      ),
                      Expanded(
                        child: _TimerWheelColumn(
                          maxValue: 59,
                          unitLabel: 'min',
                          initialValue: _pickedMinutes,
                          onChanged: (int v) =>
                              setState(() => _pickedMinutes = v),
                        ),
                      ),
                      Expanded(
                        child: _TimerWheelColumn(
                          maxValue: 59,
                          unitLabel: 'sec',
                          initialValue: _pickedSeconds,
                          onChanged: (int v) =>
                              setState(() => _pickedSeconds = v),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Quick preset pills for effortless testing.
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    _TimerPresetPill(
                      label: '10 sec',
                      onTap: () => _startTimer(overrideSeconds: 10),
                    ),
                    _TimerPresetPill(
                      label: '1 min',
                      onTap: () => _startTimer(overrideSeconds: 60),
                    ),
                    _TimerPresetPill(
                      label: '5 min',
                      onTap: () => _startTimer(overrideSeconds: 300),
                    ),
                  ],
                ),
              ] else ...<Widget>[
                const SizedBox(height: 12),
                SizedBox(
                  width: 248,
                  height: 248,
                  child: CustomPaint(
                    painter: _TimerRingPainter(
                      progress: _totalSeconds == 0
                          ? 0
                          : (_remainingSeconds / _totalSeconds).clamp(0, 1),
                      isFinished: _timerFinished,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            _timerFinished
                                ? 'Done'
                                : _formatDuration(_remainingSeconds),
                            style: const TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontSize: 52,
                              fontWeight: FontWeight.w200,
                              letterSpacing: -1.5,
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                _timerFinished
                                    ? CupertinoIcons.bell_slash_fill
                                    : CupertinoIcons.bell_fill,
                                size: 13,
                                color: const Color(0x88FFFFFF),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _timerFinished
                                    ? 'Silent timer complete'
                                    : formatAlkmaarHm(
                                        alkmaarNow.add(
                                          Duration(seconds: _remainingSeconds),
                                        ),
                                      ),
                                style: const TextStyle(
                                  color: Color(0x99FFFFFF),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 26),
              // Classic iOS circular Cancel + Start / Pause / Resume buttons.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _IosCircleControlButton(
                    label: _timerFinished ? 'Reset' : 'Cancel',
                    fillColor: const Color(0xFF2C2C2E),
                    textColor: hasActiveSession
                        ? const Color(0xFFFFFFFF)
                        : const Color(0x66FFFFFF),
                    onTap: hasActiveSession ? _cancelTimer : null,
                  ),
                  if (!hasActiveSession)
                    _IosCircleControlButton(
                      label: 'Start',
                      fillColor: const Color(0xFF15381D),
                      textColor: const Color(0xFF30D158),
                      onTap: _startTimer,
                    )
                  else if (_timerFinished)
                    _IosCircleControlButton(
                      label: 'Again',
                      fillColor: const Color(0xFF15381D),
                      textColor: const Color(0xFF30D158),
                      onTap: () => _startTimer(overrideSeconds: _totalSeconds),
                    )
                  else
                    _IosCircleControlButton(
                      label: _timerPaused ? 'Resume' : 'Pause',
                      fillColor: _timerPaused
                          ? const Color(0xFF15381D)
                          : const Color(0xFF3D2709),
                      textColor: _timerPaused
                          ? const Color(0xFF30D158)
                          : _clockOrange,
                      onTap: _togglePauseTimer,
                    ),
                ],
              ),
              const SizedBox(height: 22),
              // Authentic iOS "When Timer Ends" info row.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'When Timer Ends',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      CupertinoIcons.bell_slash_fill,
                      size: 14,
                      color: Color(0x88FFFFFF),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Silent (Web)',
                      style: TextStyle(
                        color: Color(0x88FFFFFF),
                        fontSize: 14,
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

  Widget _buildTabBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(0, 8, 0, widget.isIpad ? 22 : 24),
      decoration: const BoxDecoration(
        color: Color(0xE60D0D0F),
        border: Border(
          top: BorderSide(color: Color(0x22FFFFFF)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          _ClockTabButton(
            icon: CupertinoIcons.alarm_fill,
            label: 'Alarms',
            selected: _tab == _ClockTab.alarms,
            onTap: () => setState(() => _tab = _ClockTab.alarms),
          ),
          _ClockTabButton(
            icon: CupertinoIcons.timer,
            label: 'Timers',
            selected: _tab == _ClockTab.timers,
            onTap: () => setState(() => _tab = _ClockTab.timers),
          ),
        ],
      ),
    );
  }

  Widget _buildAddAlarmModal() {
    return ColoredBox(
      color: const Color(0xB3000000),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 345),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C1E),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0x26FFFFFF)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => setState(() => _showingAddAlarm = false),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: _clockOrange,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Add Alarm',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _saveNewAlarm,
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            color: _clockOrange,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 140,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _TimerWheelColumn(
                          maxValue: 23,
                          unitLabel: 'h',
                          initialValue: _draftHour,
                          padTwoDigits: true,
                          onChanged: (int v) => setState(() => _draftHour = v),
                        ),
                      ),
                      const Text(
                        ':',
                        style: TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Expanded(
                        child: _TimerWheelColumn(
                          maxValue: 59,
                          unitLabel: 'm',
                          initialValue: _draftMinute,
                          padTwoDigits: true,
                          onChanged: (int v) =>
                              setState(() => _draftMinute = v),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C2C2E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _labelController,
                    cursorColor: _clockOrange,
                    style: const TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 14.5,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Label (e.g. Coffee break)',
                      hintStyle: TextStyle(color: Color(0x66FFFFFF)),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClockTabButton extends StatelessWidget {
  const _ClockTabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color =
        selected ? const Color(0xFFFF9F0A) : const Color(0x88FFFFFF);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerWheelColumn extends StatelessWidget {
  const _TimerWheelColumn({
    required this.maxValue,
    required this.unitLabel,
    required this.initialValue,
    required this.onChanged,
    this.padTwoDigits = false,
  });

  final int maxValue;
  final String unitLabel;
  final int initialValue;
  final ValueChanged<int> onChanged;
  final bool padTwoDigits;

  @override
  Widget build(BuildContext context) {
    return CupertinoPicker(
      scrollController: FixedExtentScrollController(initialItem: initialValue),
      itemExtent: 34,
      squeeze: 1.15,
      onSelectedItemChanged: onChanged,
      selectionOverlay: Container(
        decoration: BoxDecoration(
          color: const Color(0x1AFFFFFF),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      children: List<Widget>.generate(maxValue + 1, (int i) {
        final String text = padTwoDigits ? i.toString().padLeft(2, '0') : '$i';
        return Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                text,
                style: const TextStyle(
                  color: Color(0xFFFFFFFF),
                  fontSize: 21,
                  fontWeight: FontWeight.w400,
                  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unitLabel,
                style: const TextStyle(
                  color: Color(0x99FFFFFF),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _TimerPresetPill extends StatelessWidget {
  const _TimerPresetPill({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x26FFFFFF)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFFFF9F0A),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _IosCircleControlButton extends StatelessWidget {
  const _IosCircleControlButton({
    required this.label,
    required this.fillColor,
    required this.textColor,
    this.onTap,
  });

  final String label;
  final Color fillColor;
  final Color textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget button = Container(
      width: 78,
      height: 78,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: fillColor, width: 2),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: fillColor,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );

    if (onTap == null) return button;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: button),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  const _TimerRingPainter({
    required this.progress,
    required this.isFinished,
  });

  final double progress;
  final bool isFinished;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width, size.height) / 2 - 6;

    // Background track.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF262629)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );

    // Active orange countdown arc.
    final Paint arcPaint = Paint()
      ..color = isFinished ? const Color(0xFF30D158) : const Color(0xFFFF9F0A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    final double sweep = isFinished ? math.pi * 2 : math.pi * 2 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isFinished != isFinished;
  }
}
