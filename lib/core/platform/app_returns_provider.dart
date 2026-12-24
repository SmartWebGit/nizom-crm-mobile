import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts how many times the person came back to the app after a while away (`AppShell` adds one).
/// Whoever keeps data on screen listens and reads it again. A provider that nobody sees now (its
/// section or screen is covered) hears of it when it is shown.
class AppReturns extends Notifier<int> {
  @override
  int build() => 0;

  void add() => state++;
}

final appReturnsProvider = NotifierProvider<AppReturns, int>(AppReturns.new);
