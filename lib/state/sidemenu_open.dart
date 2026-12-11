import 'package:signals/signals_flutter.dart';

final Signal<bool> sSideMenu = signal<bool>(
  false,
  options: const SignalOptions<bool>(name: 'sSideMenu'),
);
