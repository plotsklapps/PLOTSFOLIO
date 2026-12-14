import 'package:signals/signals_flutter.dart';

/// Which interactive in-device app or detail view is currently open.
enum ActiveOsApp {
  none,
  calculator,
  notes,
  messages,
  about,
  projects,
  weather,
  clock,
  photos,
}

/// Whether the simulated iPhone Air / iPad mini 8 is on the Lock Screen.
final Signal<bool> sIsLocked = signal<bool>(
  true,
  options: const SignalOptions<bool>(name: 'sIsLocked'),
);

/// Currently open in-device app (when [ActiveOsApp.none], Home Screen shows).
final Signal<ActiveOsApp> sActiveApp = signal<ActiveOsApp>(
  ActiveOsApp.none,
  options: const SignalOptions<ActiveOsApp>(name: 'sActiveApp'),
);

/// Simple note entry inside the built-in Apple Notes app.
class PortfolioNote {
  const PortfolioNote({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedLabel,
  });

  final String id;
  final String title;
  final String body;
  final String updatedLabel;

  PortfolioNote copyWith({
    String? title,
    String? body,
    String? updatedLabel,
  }) {
    return PortfolioNote(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedLabel: updatedLabel ?? this.updatedLabel,
    );
  }
}

/// Pre-populated notes inside Jeremy's Notes app (visitors can also edit/add!).
final Signal<List<PortfolioNote>> sNotes = signal<List<PortfolioNote>>(
  const <PortfolioNote>[
    PortfolioNote(
      id: 'welcome',
      title: 'Welcome to my phone',
      body: 'Hey! I am Jeremy Huchshorn (plotsklapps), an indie Flutter '
          'developer based in Alkmaar, The Netherlands.\n\n'
          'Everything you see here is built in native Flutter & Dart '
          'to feel like peeking into my actual iPhone Air / iPad mini.\n\n'
          'Feel free to tap around, try the Calculator, browse my Projects, '
          'or drop me a message in Messages!',
      updatedLabel: 'Pinned',
    ),
    PortfolioNote(
      id: 'projects',
      title: 'What I am building',
      body: '• GYMPLY — Clean, focused gym & workout tracker.\n'
          '• TRDLTOOL — Practical everyday utility tool.\n'
          '• TODAILY — Minimal daily task & habit companion.\n'
          '• PLOTSKLAPPS — My indie studio & open-source playground.',
      updatedLabel: 'Today',
    ),
    PortfolioNote(
      id: 'stack',
      title: 'Favorite stack',
      body: '• Flutter & Dart (iOS, Android, Web)\n'
          '• Signals for fine-grained reactive state\n'
          '• Clean UI craft & smooth micro-interactions\n'
          '• Firebase & serverless backends',
      updatedLabel: 'Alkmaar',
    ),
  ],
  options: const SignalOptions<List<PortfolioNote>>(name: 'sNotes'),
);

/// Chat message inside the Messages (Contact) app.
class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isFromVisitor,
    required this.timeLabel,
  });

  final String text;
  final bool isFromVisitor;
  final String timeLabel;
}

/// Alarm entry inside the built-in iOS Clock / Alarms app.
class ClockAlarm {
  const ClockAlarm({
    required this.id,
    required this.hour,
    required this.minute,
    required this.label,
    required this.repeatLabel,
    required this.enabled,
  });

  final String id;
  final int hour;
  final int minute;
  final String label;
  final String repeatLabel;
  final bool enabled;

  String get formattedTime {
    final String h = hour.toString().padLeft(2, '0');
    final String m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  ClockAlarm copyWith({
    int? hour,
    int? minute,
    String? label,
    String? repeatLabel,
    bool? enabled,
  }) {
    return ClockAlarm(
      id: id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      label: label ?? this.label,
      repeatLabel: repeatLabel ?? this.repeatLabel,
      enabled: enabled ?? this.enabled,
    );
  }
}

/// Premade alarms telling visitors a bit about Jeremy's day & projects.
final Signal<List<ClockAlarm>> sAlarms = signal<List<ClockAlarm>>(
  const <ClockAlarm>[
    ClockAlarm(
      id: 'coffee',
      hour: 7,
      minute: 15,
      label: 'Coffee & Flutter news',
      repeatLabel: 'Every day',
      enabled: true,
    ),
    ClockAlarm(
      id: 'gymply',
      hour: 8,
      minute: 30,
      label: 'GYM time with GYMPLY',
      repeatLabel: 'Mon, Wed, Fri',
      enabled: true,
    ),
    ClockAlarm(
      id: 'trdltool',
      hour: 13,
      minute: 0,
      label: 'Meeting Timo for TRDLtool',
      repeatLabel: 'Weekdays',
      enabled: true,
    ),
    ClockAlarm(
      id: 'todaily',
      hour: 17,
      minute: 0,
      label: 'Daily check-in with TODAILY',
      repeatLabel: 'Weekdays',
      enabled: true,
    ),
    ClockAlarm(
      id: 'plotsklapps',
      hour: 20,
      minute: 30,
      label: 'Side projects · plotsklapps',
      repeatLabel: 'Tue, Thu, Sun',
      enabled: false,
    ),
  ],
  options: const SignalOptions<List<ClockAlarm>>(name: 'sAlarms'),
);

/// Conversation shown in the Messages / Contact app.
final Signal<List<ChatMessage>> sMessages = signal<List<ChatMessage>>(
  const <ChatMessage>[
    ChatMessage(
      text: 'Hey there! Welcome to my portfolio 👋',
      isFromVisitor: false,
      timeLabel: 'Alkmaar, NL',
    ),
    ChatMessage(
      text: 'Want to chat about Flutter, GYMPLY, or a project together? '
          'Type a message below and send it straight to me.',
      isFromVisitor: false,
      timeLabel: 'Just now',
    ),
  ],
  options: const SignalOptions<List<ChatMessage>>(name: 'sMessages'),
);
