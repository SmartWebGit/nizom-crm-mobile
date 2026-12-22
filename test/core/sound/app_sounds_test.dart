import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/sound/sound_engine.dart';

import '../../support/record_sounds.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  void playEach() => AppSound.values.forEach(AppSounds.play);
  final important = AppSound.values.where((sound) => sound.important);

  group('the setting', () {
    test('all: every sound', () {
      final played = recordSounds();
      playEach();
      expect(played, AppSound.values);
    });

    test('important: the results and the moments, no touches', () {
      final played = recordSounds(SoundLevel.important);
      playEach();
      expect(played, important);
      expect(played, isNot(contains(AppSound.tap)));
      expect(played, contains(AppSound.error));
    });

    test('off: silence', () {
      final played = recordSounds(SoundLevel.off);
      playEach();
      expect(played, isEmpty);
    });
  });

  test('a hidden app is silent', () {
    final played = recordSounds();
    addTearDown(
      () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
    );

    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    playEach();
    expect(played, isEmpty);

    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    AppSounds.play(AppSound.tap);
    expect(played, [AppSound.tap]);
  });

  test('with a screen reader the touches do not talk over its voice', () {
    final played = recordSounds();
    binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(binding.platformDispatcher.clearAccessibilityFeaturesTestValue);

    playEach();
    expect(played, important);
  });

  test('every sound has its files', () {
    for (final asset in AppSound.values.expand((sound) => sound.assets)) {
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });

  group('on the phone', () {
    final played = <Object?>[];
    final loaded = <Object?>[];

    setUp(() {
      played.clear();
      loaded.clear();
      AppSounds.level = SoundLevel.all;
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SoundEngine.channel,
        (call) async => switch (call.method) {
          'load' => loaded.addAll(call.arguments as List),
          _ => played.add((call.arguments as Map)['asset']),
        },
      );
    });
    tearDown(() {
      AppSounds.level = SoundLevel.off;
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SoundEngine.channel,
        null,
      );
    });

    test('init loads every file; a frequent sound changes its twin', () async {
      await AppSounds.init();
      expect(loaded, AppSound.values.expand((sound) => sound.assets));

      // The rules go by the real clock: touches closer than 80 ms are one.
      for (var i = 0; i < 4; i++) {
        AppSounds.play(AppSound.on);
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      final [first, second, third, fourth] = played;
      expect({first, second, third}, AppSound.on.assets.toSet());
      expect(fourth, first);
    });

    test('the timing rules are applied: a double tap is one sound', () async {
      await AppSounds.init();
      AppSounds.play(AppSound.lesson);
      AppSounds.play(AppSound.lesson);
      await Future<void>.delayed(Duration.zero);
      expect(played, AppSound.lesson.assets);
    });
  });

  group('around a route', () {
    late List<AppSound> played;
    setUp(() => played = recordSounds());

    test('dismissed (null or false): open, then close', () async {
      expect(await AppSounds.around(Future<bool?>.value()), isNull);
      expect(await AppSounds.around(Future.value(false)), isFalse);
      expect(played, [
        AppSound.open,
        AppSound.close,
        AppSound.open,
        AppSound.close,
      ]);
    });

    test('answered: open only, the answer passes through', () async {
      expect(await AppSounds.around(Future.value(42)), 42);
      expect(played, [AppSound.open]);
    });

    test('failed: close, and the error passes through', () async {
      await expectLater(
        AppSounds.around(Future<int>.error(StateError('popped'))),
        throwsStateError,
      );
      expect(played, [AppSound.open, AppSound.close]);
    });
  });
}
