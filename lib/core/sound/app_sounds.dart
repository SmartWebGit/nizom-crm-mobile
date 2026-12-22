import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/sound_engine.dart';
import 'package:nizom_crm_mobile/core/sound/sound_rules.dart';

/// Plays the interface sounds (DESIGN.md, "Движение, вибро и звук"). Like `AppHaptics`, only shared
/// widgets and the app itself call it, next to the vibration: a toast plays the result, a sheet its
/// opening and closing, a segment or a chip the choice, a switch its new state, a journal key the
/// mark. An ordinary button or row has no sound: the vibration is enough.
///
/// Every call is safe: a sound that is switched off, says again what was just heard ([SoundRules]) or
/// cannot be played is skipped, and the action goes on.
abstract final class AppSounds {
  /// How much to play; set by `soundsLevelProvider`. Off until the setting is read, and in tests.
  static SoundLevel level = SoundLevel.off;

  static final _engine = SoundEngine();
  static final _rules = SoundRules();
  static final _clock = Stopwatch()..start();

  /// Which variant of a sound was heard last, so that the next one differs.
  static final _turns = <AppSound, int>{};

  /// Loads the files; until then a sound is skipped. Call it once the first frame is on screen.
  static Future<void> init() =>
      _engine.load([for (final sound in AppSound.values) ...sound.assets]);

  static void play(AppSound sound) {
    if (!_wanted(sound)) return;
    final played = debugPlayed;
    if (played != null) {
      played.add(sound);
      return;
    }
    final volume = _rules.volumeOf(sound, _clock.elapsed);
    if (volume == null) return;
    final turn = _turns[sound] = ((_turns[sound] ?? -1) + 1) % sound.variants;
    unawaited(
      _engine.play(
        sound.assets[turn],
        volume: volume,
        important: sound.important,
      ),
    );
  }

  /// Plays [AppSound.open] now and [AppSound.close] when [route] (a sheet, a menu, a window) is
  /// dismissed: it completes with `null` or `false`, or fails. A route that answers (a saved form, a
  /// chosen menu item, "Yes") stays silent: what follows (a toast, the next sheet) has its own sound.
  /// The future of a pushed route completes at the start of the pop, so the sound follows the finger.
  static Future<T> around<T>(Future<T> route) {
    play(AppSound.open);
    return route.then(
      (result) {
        if (result == null || result == false) play(AppSound.close);
        return result;
      },
      onError: (Object error, StackTrace stack) {
        play(AppSound.close);
        Error.throwWithStackTrace(error, stack);
      },
    );
  }

  static bool _wanted(AppSound sound) => switch (level) {
    SoundLevel.off => false,
    SoundLevel.important => sound.important && _onScreen,
    // The voice of a screen reader comes first: the touches would talk over it.
    SoundLevel.all => _onScreen && (sound.important || !_screenReader),
  };

  /// A sound from a pocket says nothing. `null`: the phone has not told the state yet.
  static bool get _onScreen {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  static bool get _screenReader => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .accessibleNavigation;

  /// In a test: what would be played, in order, instead of playing it. The setting, the screen reader
  /// and a hidden app still count; [SoundRules] do not (they go by the real clock, and have their own
  /// test). `null` (the default) plays for real.
  @visibleForTesting
  static List<AppSound>? debugPlayed;
}
