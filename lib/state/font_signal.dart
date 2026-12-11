import 'package:signals/signals.dart';

// The sFont signal is used to change the font of the application.
// In main.dart this signal is read via sFont.value in a SignalWidget. This
// feature is not yet implemented.
final Signal<String> sFont = signal<String>(
  'Teko',
  options: const SignalOptions<String>(name: 'sFont'),
);
