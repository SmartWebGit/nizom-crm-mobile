import 'dart:math';

import 'package:nizom_crm_mobile/core/sound/app_sound.dart';

/// Whether a sound that was asked for is heard, and how loud, so that one action makes one sound and
/// a long series does not tire (DESIGN.md, "Движение, вибро и звук"). Knows nothing of Flutter or of
/// the clock: the caller says what time it is.
class SoundRules {
  /// What a result silences behind it: the sheet that closes with "Saved".
  static const _hush = Duration(milliseconds: 150);

  /// The same result again within this is the same news (a double tap on a locked button).
  static const _sameNews = Duration(milliseconds: 500);

  /// "The network is back" says nothing new right after another result ("Sent").
  static const _freshNews = Duration(seconds: 2);

  /// Touches closer than this are one touch (a choice that also closes its sheet) or a held "+".
  static const _oneTouch = Duration(milliseconds: 80);

  /// A pause that ends a series of one touch.
  static const _seriesEnds = Duration(milliseconds: 1500);

  /// The volume of the first, second… touch of a series: each 1.5 dB quieter, down to -4.5.
  static const _seriesVolumes = [1.0, 0.84, 0.71, 0.60];

  AppSound? _result;
  Duration? _resultAt;
  AppSound? _touch;
  Duration? _touchAt;
  int _repeats = 0;

  /// The volume (up to 1) to play [sound] at when it is asked for at [now]; `null`: not at all.
  double? volumeOf(AppSound sound, Duration now) => sound.important
      ? _volumeOfResult(sound, now)
      : _volumeOfTouch(sound, now);

  double? _volumeOfResult(AppSound sound, Duration now) {
    if (sound == _result && _within(_sameNews, _resultAt, now)) return null;
    if (sound == AppSound.online && _within(_freshNews, _resultAt, now)) {
      return null;
    }
    _result = sound;
    _resultAt = now;
    return 1;
  }

  double? _volumeOfTouch(AppSound sound, Duration now) {
    if (_within(_hush, _resultAt, now)) return null;
    if (_within(_oneTouch, _touchAt, now)) return null;
    final again = sound == _touch && _within(_seriesEnds, _touchAt, now);
    _repeats = again ? min(_repeats + 1, _seriesVolumes.length - 1) : 0;
    _touch = sound;
    _touchAt = now;
    return _seriesVolumes[_repeats];
  }

  static bool _within(Duration span, Duration? since, Duration now) =>
      since != null && now - since < span;
}
