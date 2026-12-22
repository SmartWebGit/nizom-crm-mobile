import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';

/// Turns the sounds on for one test and returns what is played, in order, instead of playing it.
/// Call it in the test itself or in `setUp`.
List<AppSound> recordSounds([SoundLevel level = SoundLevel.all]) {
  addTearDown(() {
    AppSounds.debugPlayed = null;
    AppSounds.level = SoundLevel.off;
  });
  AppSounds.level = level;
  return AppSounds.debugPlayed = [];
}

/// An empty field is told at most once in 260 ms of the real clock (`invalidFormFeedback`): lets the
/// alarm of an earlier test pass.
Future<void> letTheLastAlarmPass(WidgetTester tester) => tester.runAsync(
  () => Future<void>.delayed(const Duration(milliseconds: 300)),
);
