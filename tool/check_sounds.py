#!/usr/bin/env python3
"""Fails when the interface sounds and the app are out of step (DESIGN.md, "Движение, вибро и звук").

    python tool/check_sounds.py

Needs only Python. It checks what nobody hears in a review:
  - the committed files are the ones `tool/build_sounds.py` makes, and there are no others;
  - AppSound (lib/core/sound/app_sound.dart) has the same sounds with as many variants;
  - the set keeps its language: a touch is short and quiet, a result is loud enough, also on a weak
    speaker, and no file starts late, clips or ends with a click;
  - the strikes of "saved" and "error" fall on the pulses of AppHaptics.
"""
import math
import re
import struct
import sys
import wave

import build_sounds as sounds

ROOT = sounds.ROOT
APP_SOUND = ROOT / 'lib' / 'core' / 'sound' / 'app_sound.dart'
APP_HAPTICS = ROOT / 'lib' / 'core' / 'theme' / 'app_haptics.dart'

# A touch or a mark, heard all day long, against `success`; a result, heard in a talking class.
TOUCH_MAX_LEVEL, TOUCH_MAX_MS = -9, 150
RESULT_MIN_LEVEL = -3
# The worst phones play nothing under 900 Hz: there a sound may lose this much more than `success`.
WEAK_CORNER, WEAK_LOSS = 900, 5
PEAK_MAX = -3.0  # dB under the limit of the file
START_MAX_MS = 5  # by then a sound is within 12 dB of its peak: later it lags behind the finger
END_MAX = 40  # of 32767: a higher last sample clicks


def app_sounds(text):
    """`{file name: (variants, important)}` of the AppSound enum."""
    found = {}
    for name, rest in re.findall(r"^  \w+\('(\w+)'([^)]*)\)[,;]", text, re.M):
        variants = re.search(r'variants: (\d+)', rest)
        found[name] = (int(variants.group(1)) if variants else 1, 'important: true' in rest)
    return found


def enum_problems(app, score):
    """AppSound against SCORE. `push` is played by Android itself, so the app does not know it."""
    ours = {name: sound for name, sound in score.items() if name != 'push'}
    problems = [f'"{name}" is in SCORE, but AppSound has no such sound' for name in ours if name not in app]
    for name, (variants, important) in app.items():
        if name not in ours:
            problems.append(f'"{name}" is in AppSound, but SCORE has no such sound')
            continue
        sound = ours[name]
        if variants != sound.variants:
            problems.append(f'"{name}" has {sound.variants} variants in SCORE and {variants} in AppSound')
        if important and sound.level < RESULT_MIN_LEVEL:
            problems.append(f'"{name}" is a result: {sound.level} dB is too quiet, {RESULT_MIN_LEVEL} is the least')
        if not important and (sound.level > TOUCH_MAX_LEVEL or sound.ms > TOUCH_MAX_MS):
            problems.append(f'"{name}" is a touch: {sound.level} dB, {sound.ms} ms; at most {TOUCH_MAX_LEVEL} dB, {TOUCH_MAX_MS} ms')
    return problems


def pulse_problems(text, score):
    """The gap between the two strikes against the gap between the two pulses."""
    problems = []
    for name in ('success', 'error'):
        gap = int(re.search(rf'_{name}Gap = Duration\(milliseconds: (\d+)\)', text).group(1))
        strikes = [hit.at for hit in score[name].hits]
        if strikes != [0, gap]:
            problems.append(f'"{name}" strikes at {strikes} ms, AppHaptics.{name} vibrates at [0, {gap}]')
    return problems


def read(path):
    with wave.open(str(path), 'rb') as f:
        shape = (f.getnchannels(), f.getsampwidth(), f.getframerate())
        if shape != (1, 2, sounds.RATE):
            raise ValueError(f'must be 16-bit mono at {sounds.RATE} Hz')
        data = f.readframes(f.getnframes())
    return struct.unpack(f'<{len(data) // 2}h', data)


def sample_problems(samples):
    """What is wrong with the shape of one sound, whatever it plays."""
    peak = max(abs(v) for v in samples)
    problems = []
    if 20 * math.log10(peak / 32767) > PEAK_MAX:
        problems.append(f'the peak is above {PEAK_MAX} dB')
    if next(i for i, v in enumerate(samples) if abs(v) > peak / 4) > START_MAX_MS * sounds.RATE / 1000:
        problems.append(f'starts later than {START_MAX_MS} ms')
    if abs(samples[-1]) > END_MAX:
        problems.append('is cut at the end: it clicks')
    return problems


def file_problems():
    problems = []
    weak = {}
    expected = set()
    for name in sounds.SCORE:
        for variant, file in enumerate(sounds.files_of(name)):
            path = sounds.path_of(name, file)
            expected.add(path)
            where = path.relative_to(ROOT).as_posix()
            if not path.exists():
                problems.append(f'{where} is missing: run python tool/build_sounds.py')
                continue
            try:
                samples = read(path)
            except (ValueError, wave.Error, EOFError) as error:
                problems.append(f'{where}: {error}')
                continue
            made = [round(v * 32767) for v in sounds.render(name, variant)]
            # Another machine may round the last bit the other way.
            if len(made) != len(samples) or any(abs(a - b) > 1 for a, b in zip(made, samples)):
                problems.append(f'{where} is not what SCORE says: run python tool/build_sounds.py')
            problems += [f'{where} {problem}' for problem in sample_problems(samples)]
            if variant == 0:
                weak[name] = sounds.loudness([v / 32767 for v in samples], WEAK_CORNER) - sounds.SCORE[name].level
    for folder in (sounds.OUT, sounds.PUSH.parent):
        problems += [f'{path.relative_to(ROOT).as_posix()} is not of the set: delete it or add it to SCORE'
                     for path in sorted(folder.iterdir()) if path not in expected and path.name != 'keep.xml']
    problems += [f'"{name}" is lost on a weak speaker ({loss:.0f} dB): give it higher notes'
                 for name, level in weak.items()
                 if (loss := level - weak['success']) < -WEAK_LOSS]
    return problems


def main():
    problems = (enum_problems(app_sounds(APP_SOUND.read_text(encoding='utf-8')), sounds.SCORE)
                + pulse_problems(APP_HAPTICS.read_text(encoding='utf-8'), sounds.SCORE) + file_problems())
    for problem in problems:
        print(problem)
    if problems:
        sys.exit(1)
    print('sounds: ok')


if __name__ == '__main__':
    main()
