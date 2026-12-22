import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/sound_rules.dart';

void main() {
  late SoundRules rules;
  setUp(() => rules = SoundRules());

  /// The volume of [sound] asked for [ms] milliseconds after the start.
  double? at(int ms, AppSound sound) =>
      rules.volumeOf(sound, Duration(milliseconds: ms));

  test('the first touch and the first result are heard in full', () {
    expect(at(0, AppSound.tap), 1);
    expect(at(0, AppSound.success), 1);
  });

  group('a result', () {
    test('silences the touches right behind it, then they are back', () {
      expect(at(0, AppSound.success), 1);
      expect(at(149, AppSound.close), isNull);
      expect(at(150, AppSound.tap), 1);
    });

    test('is heard over a touch that was first', () {
      expect(at(0, AppSound.on), 1);
      expect(at(10, AppSound.warning), 1);
    });

    test('is told once: a double tap on a locked button', () {
      expect(at(0, AppSound.warning), 1);
      expect(at(499, AppSound.warning), isNull);
      expect(at(500, AppSound.warning), 1);
    });

    test('another one is heard at once: a refusal after a warning', () {
      expect(at(0, AppSound.warning), 1);
      expect(at(100, AppSound.error), 1);
    });

    test('never fades', () {
      for (var ms = 0; ms < 6000; ms += 600) {
        expect(at(ms, AppSound.success), 1);
      }
    });
  });

  group('"the network is back"', () {
    test('is silent right after another result', () {
      expect(at(0, AppSound.success), 1);
      expect(at(1999, AppSound.online), isNull);
      expect(at(2000, AppSound.online), 1);
    });

    test('is heard over the touches', () {
      expect(at(0, AppSound.tap), 1);
      expect(at(10, AppSound.online), 1);
    });
  });

  group('touches', () {
    test('of one gesture make one sound', () {
      expect(at(0, AppSound.tap), 1);
      // The choice also closed its sheet.
      expect(at(79, AppSound.close), isNull);
      expect(at(80, AppSound.close), 1);
    });

    test('in a series get quieter, but never silent', () {
      final volumes = [for (var i = 0; i < 12; i++) at(i * 400, AppSound.on)!];
      expect(volumes.take(4), [1, 0.84, 0.71, 0.60]);
      expect(volumes.skip(4), everyElement(0.60));
    });

    test('are loud again after a pause', () {
      at(0, AppSound.on);
      expect(at(400, AppSound.on), 0.84);
      expect(at(1899, AppSound.on), 0.71);
      expect(at(3399, AppSound.on), 1);
    });

    test('a different one is new: it starts in full', () {
      at(0, AppSound.on);
      at(400, AppSound.on);
      expect(at(800, AppSound.absent), 1);
      expect(at(1200, AppSound.on), 1);
    });

    test('a held "+" does not rattle: at most every 80 ms', () {
      final heard = [
        for (var ms = 0; ms < 800; ms += 40)
          if (at(ms, AppSound.up) != null) ms,
      ];
      expect(heard, [for (var ms = 0; ms < 800; ms += 80) ms]);
    });
  });
}
