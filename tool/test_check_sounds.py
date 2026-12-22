"""Tests for tool/check_sounds.py: the set against the app, the shape of a sound, the files.

    python3 tool/test_check_sounds.py
"""
import math
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import check_sounds as cs

sounds = cs.sounds
TAP = sounds.SCORE['tap']
SUCCESS = sounds.SCORE['success']


def tone(ms=100, level=0.3, start=0, end=0.0):
    """A sine that fades from `level` to `end`, after `start` ms of silence."""
    n = round(ms * sounds.RATE / 1000)
    wave = [math.sin(math.tau * 900 * i / sounds.RATE) * (level + (end - level) * i / n) for i in range(n)]
    wave[-1] = end
    return [0] * round(start * sounds.RATE / 1000) + [round(v * 32767) for v in wave]


class AppSoundTests(unittest.TestCase):
    def test_the_enum_is_read_with_its_variants(self):
        text = """
enum AppSound {
  /// A choice ('like this').
  tap('tap', variants: 3),

  /// Money.
  moneyIn('money_in', important: true);

  const AppSound(this._name, {this.variants = 1, this.important = false});
"""
        self.assertEqual(cs.app_sounds(text), {'tap': (3, False), 'money_in': (1, True)})

    def test_the_two_lists_agree(self):
        score = {'tap': TAP, 'success': SUCCESS, 'push': SUCCESS}
        app = {'tap': (3, False), 'success': (1, True)}
        self.assertEqual(cs.enum_problems(app, score), [])

    def test_a_missing_an_extra_and_a_wrong_variant(self):
        problems = cs.enum_problems({'tap': (1, False), 'bye': (1, True)}, {'tap': TAP, 'success': SUCCESS})
        self.assertEqual(len(problems), 3)
        self.assertIn('AppSound has no such sound', problems[0])
        self.assertIn('3 variants in SCORE and 1 in AppSound', problems[1])
        self.assertIn('SCORE has no such sound', problems[2])

    def test_a_loud_touch_and_a_quiet_result(self):
        score = {'tap': TAP._replace(level=-3), 'success': SUCCESS._replace(level=-8)}
        problems = cs.enum_problems({'tap': (3, False), 'success': (1, True)}, score)
        self.assertEqual(['is a touch' in p for p in problems], [True, False])
        self.assertIn('too quiet', problems[1])


class PulseTests(unittest.TestCase):
    HAPTICS = '''
  static const _successGap = Duration(milliseconds: 60);
  static const _errorGap = Duration(milliseconds: 90);
'''

    def test_a_strike_beside_the_pulse(self):
        problems = cs.pulse_problems(self.HAPTICS, sounds.SCORE)
        self.assertEqual(len(problems), 1)
        self.assertIn('"error" strikes at [0, 80] ms', problems[0])


class SampleTests(unittest.TestCase):
    def test_a_good_sound(self):
        self.assertEqual(cs.sample_problems(tone()), [])

    def test_a_loud_a_late_and_a_cut_one(self):
        self.assertIn('peak', cs.sample_problems(tone(level=0.9))[0])
        self.assertIn('starts later', cs.sample_problems(tone(start=20))[0])
        self.assertIn('clicks', cs.sample_problems(tone(end=0.1))[0])


class FileTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)
        (self.root / 'raw').mkdir()
        for patch in (
            mock.patch.object(cs, 'ROOT', self.root),
            mock.patch.object(sounds, 'OUT', self.root / 'sounds'),
            mock.patch.object(sounds, 'PUSH', self.root / 'raw' / 'push.wav'),
            mock.patch.dict(sounds.SCORE, {'success': SUCCESS}, clear=True),
        ):
            patch.start()
            self.addCleanup(patch.stop)
        self.made = sounds.render('success', 0)
        self.file = self.root / 'sounds' / 'success.wav'
        sounds.save(self.file, self.made)

    def test_the_committed_file_is_the_made_one(self):
        self.assertEqual(cs.file_problems(), [])

    def test_a_file_changed_by_hand(self):
        sounds.save(self.file, [v * 0.9 for v in self.made])
        self.assertIn('is not what SCORE says', cs.file_problems()[0])

    def test_a_missing_and_an_extra_file(self):
        self.file.rename(self.root / 'sounds' / 'old.wav')
        with mock.patch.dict(sounds.SCORE, {'success': SUCCESS, 'tap': TAP._replace(variants=1)}):
            sounds.save(self.root / 'sounds' / 'success.wav', self.made)
            problems = cs.file_problems()
        self.assertEqual(problems, ['sounds/tap.wav is missing: run python tool/build_sounds.py',
                                    'sounds/old.wav is not of the set: delete it or add it to SCORE'])


if __name__ == '__main__':
    unittest.main()
