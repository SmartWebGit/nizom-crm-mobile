import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the splash logo has played (or was skipped because animations are off). Until then the
/// router keeps the app on the splash screen, even when the session is already known, so the logo
/// is seen whole once per launch. It never goes back to false: a later trip through the splash
/// (none today) would not wait again.
class SplashDone extends Notifier<bool> {
  @override
  bool build() => false;

  void markDone() => state = true;
}

final splashDoneProvider = NotifierProvider<SplashDone, bool>(SplashDone.new);
