import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';

void main() {
  late List<String> played;

  setUp(() => played = AppSounds.debugPlayed = []);
  tearDown(() {
    AppSounds.debugPlayed = null;
    AppSounds.level = SoundLevel.off;
  });

  void playEach() {
    AppSounds.success();
    AppSounds.select();
    AppSounds.check();
    AppSounds.disconnect();
  }

  test('all: every cue plays, the stepper as progress-step', () {
    AppSounds.level = SoundLevel.all;
    playEach();
    AppSounds.step();
    expect(played, [
      'success',
      'select',
      'check',
      'disconnect',
      'progress-step',
    ]);
  });

  test('important: only the result, the network, signing in and out', () {
    AppSounds.level = SoundLevel.important;
    playEach();
    AppSounds.unlock();
    AppSounds.open();
    expect(played, ['success', 'disconnect', 'unlock']);
  });

  test('a switch plays its new state, a key of a row its removal', () {
    AppSounds.level = SoundLevel.all;
    AppSounds.toggle(on: true);
    AppSounds.toggle(on: false);
    AppSounds.deselect();
    expect(played, ['toggle-on', 'toggle-off', 'deselect']);
  });

  test('important ignores the switches and the keys', () {
    AppSounds.level = SoundLevel.important;
    AppSounds.toggle(on: true);
    AppSounds.deselect();
    expect(played, isEmpty);
  });

  test('a result is the loudest, a frequent step about half as loud', () {
    expect(AppSounds.debugVolumeOf('success'), 1);
    expect(
      AppSounds.debugVolumeOf('select'),
      lessThan(AppSounds.debugVolumeOf('success')),
    );
    expect(AppSounds.debugVolumeOf('progress-step'), closeTo(0.5, 0.05));
    for (final file in ['error', 'warning', 'open', 'swipe', 'toggle-off']) {
      expect(AppSounds.debugVolumeOf(file), inExclusiveRange(0, 1));
    }
  });

  test('every cue has its file in assets/sounds', () {
    for (final file in AppSounds.debugFiles) {
      expect(
        File('assets/sounds/$file.mp3').existsSync(),
        isTrue,
        reason: file,
      );
    }
  });

  test('off: silence', () {
    AppSounds.level = SoundLevel.off;
    playEach();
    expect(played, isEmpty);
  });

  test('without init the real player is skipped, nothing throws', () {
    AppSounds.debugPlayed = null;
    AppSounds.level = SoundLevel.all;
    expect(AppSounds.success, returnsNormally);
    expect(AppSounds.select, returnsNormally);
  });

  group('around a route', () {
    setUp(() => AppSounds.level = SoundLevel.all);

    test('dismissed (null or false): open, then close', () async {
      expect(await AppSounds.around(Future<bool?>.value()), isNull);
      expect(await AppSounds.around(Future.value(false)), isFalse);
      expect(played, ['open', 'close', 'open', 'close']);
    });

    test('answered: open only, the answer passes through', () async {
      expect(await AppSounds.around(Future.value(42)), 42);
      expect(played, ['open']);
    });

    test('failed: close, and the error passes through', () async {
      await expectLater(
        AppSounds.around(Future<int>.error(StateError('popped'))),
        throwsStateError,
      );
      expect(played, ['open', 'close']);
    });
  });
}
