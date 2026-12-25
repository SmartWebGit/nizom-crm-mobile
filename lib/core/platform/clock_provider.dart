import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

/// Current Dushanbe wall clock. Tests override this to freeze or advance time.
final clockNowProvider = Provider<DateTime Function()>((ref) => dushanbeNow);

/// Emits the Dushanbe wall clock (truncated to the minute) when the minute changes, so live lesson
/// countdowns update without extra network calls or unnecessary rebuilds every 30 seconds.
final liveClockProvider = StreamProvider.autoDispose<DateTime>((ref) {
  final now = ref.watch(clockNowProvider);
  DateTime minute(DateTime value) =>
      DateTime(value.year, value.month, value.day, value.hour, value.minute);

  var last = minute(now());
  final controller = StreamController<DateTime>();
  controller.add(last);
  final timer = Timer.periodic(const Duration(seconds: 30), (_) {
    final next = minute(now());
    if (next != last) {
      last = next;
      controller.add(next);
    }
  });
  ref.onDispose(() {
    timer.cancel();
    unawaited(controller.close());
  });
  return controller.stream;
});
