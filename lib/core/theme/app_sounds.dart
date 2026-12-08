import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// The five interface sounds (DESIGN.md, "Движение, вибро и звук"). Like `AppHaptics`, only shared
/// widgets call them: a toast plays the result, a sheet, a menu, a popover and the confirmation
/// window play opening and closing. A tap has no sound (the vibration is enough, and a mentor
/// works in class).
///
/// The sounds are UI SFX, feel "Zen" (CC0, chosen by the team): `assets/sounds/<cue>.mp3`, imported
/// by `tool/import_sounds.py`. They mix with the person's music without pausing it and follow the
/// phone's silent mode. [enabled] mirrors the
/// "Sounds" switch of the profile (`soundsEnabledProvider`). Until [init] has run (and in tests)
/// every call does nothing; a sound that fails is skipped, it never breaks the action.
abstract final class AppSounds {
  /// Whether the person wants sounds; set by `soundsEnabledProvider`.
  static bool enabled = false;

  /// Saved, the lesson is held.
  static void success() => _play(_Cue.success);

  /// Cannot save, no rights.
  static void error() => _play(_Cue.error);

  /// A warning toast (the center is read-only, check a field).
  static void warning() => _play(_Cue.warning);

  /// A sheet, a menu, a popover or the confirmation window opens.
  static void open() => _play(_Cue.open);

  /// The same is dismissed without a choice (the "×", a swipe, a tap outside, "back", "Cancel").
  static void close() => _play(_Cue.close);

  /// Plays [open] now and [close] when [route] (a sheet, a menu, a window) is dismissed: it
  /// completes with `null` or `false`, or fails. A route that answers (a saved form, a chosen menu
  /// item, "Yes") stays silent: what follows (a toast, the next sheet) plays its own sound, and two
  /// at once would blur. The future of a pushed route completes at the start of the pop, so the
  /// sound follows the finger.
  static Future<T> around<T>(Future<T> route) {
    open();
    return route.then(
      (result) {
        if (result == null || result == false) close();
        return result;
      },
      onError: (Object error, StackTrace stack) {
        close();
        Error.throwWithStackTrace(error, stack);
      },
    );
  }

  /// Loads the sounds once, at start-up; the first frame does not wait for it.
  /// A cue that fails to load stays silent; a second call retries only the missing ones.
  static Future<void> init() async {
    try {
      await AudioPlayer.global.setAudioContext(_context);
    } on Object catch (error) {
      debugPrint('AppSounds: no audio context: $error');
    }
    for (final cue in _Cue.values) {
      if (_pools.containsKey(cue)) continue;
      try {
        _pools[cue] = await AudioPool.create(
          source: AssetSource('sounds/${cue.name}.mp3'),
          maxPlayers: _maxAtOnce,
          audioContext: _context,
          playerMode: PlayerMode.lowLatency,
        );
      } on Object catch (error) {
        debugPrint('AppSounds: ${cue.name} not loaded: $error');
      }
    }
  }

  static final _pools = <_Cue, AudioPool>{};

  /// How many copies of one cue may sound at once. The pool keeps this many players; a third one
  /// would be created and never disposed (a low-latency pool only releases it), so it is skipped.
  static const _maxAtOnce = 2;
  static final _playing = <_Cue, int>{};

  /// UI sounds: mixed with other audio, never take its focus, quiet when the phone is silent
  /// (iOS "ambient"; Android "sonification", the stream of the system's own UI sounds).
  static final _context = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.assistanceSonification,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  /// Longer than every sound: a low-latency player does not report its end, so it is freed after
  /// this.
  static const _release = Duration(seconds: 1);

  static void _play(_Cue cue) {
    final pool = _pools[cue];
    final playing = _playing[cue] ?? 0;
    if (!enabled || pool == null || playing >= _maxAtOnce) return;
    _playing[cue] = playing + 1;
    unawaited(_start(cue, pool));
  }

  /// At full volume: UI SFX balances the cues of a feel itself. A cue whose player fails is dropped,
  /// so it does not fail again at every toast.
  static Future<void> _start(_Cue cue, AudioPool pool) async {
    try {
      final stop = await pool.start();
      Timer(_release, () {
        _playing[cue] = (_playing[cue] ?? 1) - 1;
        unawaited(stop().catchError((Object _) {}));
      });
    } on Object catch (error) {
      _playing[cue] = (_playing[cue] ?? 1) - 1;
      _pools.remove(cue);
      debugPrint('AppSounds: ${cue.name} failed: $error');
    }
  }
}

/// The cues of UI SFX the app plays; the name is the file in `assets/sounds/`.
enum _Cue { success, error, warning, open, close }
