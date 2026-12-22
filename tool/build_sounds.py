#!/usr/bin/env python3
"""Makes the interface sounds of the app (DESIGN.md, "Движение, вибро и звук").

    python tool/build_sounds.py     # writes assets/sounds/*.wav and the sound of a notification

Needs only Python. The sounds are drawn by this script, not recorded and not taken from a pack, so
there is no license to keep. One instrument plays them all: a wooden key on felt with a small tine
under it, the sound of the app's tactile keys.

SCORE is the whole set: what each sound plays, how long and how loud it is. To change a sound, edit
its line, run this script and `python tool/check_sounds.py`, listen on a phone and commit the files.
A new sound also needs its value in lib/core/sound/app_sound.dart.

The language of the set (keep it when adding a sound):
  - up is good, on, came; down is gone, off, removed; two equal hits say "look here";
  - all notes are of one scale (D major pentatonic), so any two sounds in a row agree;
  - the more often a sound is heard, the shorter and quieter it is;
  - notes start at 587 Hz: a phone speaker hardly plays anything lower.

Levels are set as a phone speaker plays them and an ear hears them (`loudness`), not by the peak of
the file: that is why a short knock and a long melody of one level look so different in an editor.
"""
import math
import random
import struct
import wave
from pathlib import Path
from typing import NamedTuple

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'assets' / 'sounds'
PUSH = ROOT / 'android' / 'app' / 'src' / 'main' / 'res' / 'raw' / 'push.wav'

# 48 kHz is what phones run at: Android plays such a file without resampling, on its fast path.
RATE = 48_000

NOTES = {'D5': 587.33, 'E5': 659.26, 'F#5': 739.99, 'A5': 880.00, 'B5': 987.77, 'D6': 1174.66,
         'E6': 1318.51, 'F#6': 1479.98}


class Hit(NamedTuple):
    """One strike of the instrument."""

    note: str
    at: int = 0       # ms from the start of the sound
    level: float = 0  # dB against the loudest strike of the sound
    ring: int = 0     # ms until the strike is 60 dB down (a knock ignores it)


class Sound(NamedTuple):
    level: float  # dB against `success`, see `loudness`
    ms: int       # length of the file, the last third fades out
    voice: str    # how the key is struck: a method of Instrument
    hits: tuple
    variants: int = 1      # near twins of a sound that comes in a row: twenty equal ones rattle
    bright: float = 1.0    # share of the overtones
    room: float | None = None  # dB of the reflections of a small room


SCORE = {
    # A touch: a knock without a note, the quietest. The sheet is the wooden shadow of saved/removed.
    'tap': Sound(-15, 60, 'knock', (Hit('D6'),), variants=3),
    'open': Sound(-13, 120, 'knock', (Hit('A5', 0, -3), Hit('D6', 55))),
    'close': Sound(-14, 120, 'knock', (Hit('D6', 0, -3), Hit('A5', 55))),
    'up': Sound(-13, 85, 'note', (Hit('E6', ring=110),), variants=3, bright=0.8),
    'down': Sound(-13, 85, 'note', (Hit('B5', ring=110),), variants=3, bright=0.8),
    # A state: one short note, the better the higher. The four of them are also the four marks.
    'on': Sound(-9, 150, 'note', (Hit('D6', ring=240),), variants=3),
    'late': Sound(-9, 150, 'note', (Hit('B5', ring=240),), variants=3, bright=0.85),
    'off': Sound(-10, 150, 'note', (Hit('A5', ring=240),), variants=3, bright=0.7),
    'absent': Sound(-9, 150, 'note', (Hit('F#5', ring=240),), variants=3, bright=0.8),
    # A result. The strikes of success and error fall on the pulses of AppHaptics.
    'success': Sound(0, 420, 'note', (Hit('A5', 0, -4, 300), Hit('D6', 60, 0, 520)), room=-19),
    'removed': Sound(-3, 360, 'note', (Hit('D6', 0, -2, 240), Hit('A5', 60, 0, 400)), bright=0.6, room=-19),
    'warning': Sound(-2, 340, 'matte', (Hit('B5', 0, -1, 150), Hit('B5', 80, 0, 300)), room=-20),
    'error': Sound(0, 360, 'thud', (Hit('F#5', 0, 0, 130), Hit('F#5', 80, -0.5, 130)), room=-20),
    # A moment: rare and told at length.
    'lesson': Sound(1, 900, 'note', (Hit('D5', 0, -5, 550), Hit('A5', 90, -4, 600), Hit('D6', 180, -3, 700),
                                     Hit('F#6', 300, 0, 950)), room=-16),
    'money_in': Sound(1, 700, 'coin', (Hit('B5', 0, -4, 340), Hit('F#6', 70, 0, 800)), room=-18),
    'money_out': Sound(-1, 640, 'coin', (Hit('F#6', 0, -3, 300), Hit('B5', 70, 0, 700)), room=-18),
    'welcome': Sound(0, 980, 'note', (Hit('D5', 0, -5, 600), Hit('F#5', 110, -4, 600), Hit('A5', 220, -3, 700),
                                      Hit('D6', 360, 0, 1050)), room=-15),
    'offline': Sound(-2, 520, 'muffled', (Hit('E6', 0, -1, 300), Hit('A5', 140, 0, 450)), room=-19),
    'online': Sound(-2, 540, 'note', (Hit('A5', 0, -4, 340), Hit('E6', 140, 0, 600)), room=-19),
    # A notification: the beginning of `welcome`, so that Nizom is recognized. Android plays it.
    'push': Sound(1, 920, 'note', (Hit('D5', 0, -3, 550), Hit('F#5', 110, -2, 600), Hit('A5', 220, 0, 950)),
                  bright=1.2, room=-15),
}

# The level of `success` in `loudness`; the peaks of the whole set then stay a few dB under the limit.
SUCCESS_LEVEL = -21.0


def files_of(name):
    """The file names of a sound, without `.wav`: `success`, or `tap_1`, `tap_2`, `tap_3`."""
    count = SCORE[name].variants
    return [name] if count == 1 else [f'{name}_{k + 1}' for k in range(count)]


# ---------------------------------------------------------------- signal


def gain(level):
    return 10 ** (level / 20)


def silence(seconds):
    return [0.0] * round(seconds * RATE)


def mix(into, part, at=0.0, volume=1.0):
    """Adds `part` into `into` from the second `at`; what does not fit is cut."""
    start = round(at * RATE)
    for i, x in enumerate(part[:max(0, len(into) - start)]):
        into[start + i] += x * volume
    return into


def ring(out, freq, seconds, amp, attack, phase=0.0):
    """Adds a partial: a sine that starts at `amp` and is 60 dB down after `seconds`. It rises over
    `attack` (a second, faster decay is taken away from the first), so the start does not click."""
    step = math.tau * freq / RATE
    n = min(len(out), int(seconds * RATE * 1.35) + 1)
    for decay, sign in ((0.0, 1), (1 / (attack * RATE), -1)):
        r = math.exp(-6.907755 / (seconds * RATE) - decay)
        a, b = 2 * r * math.cos(step), -r * r
        y1 = sign * amp * math.sin(phase - step) / r
        y2 = sign * amp * math.sin(phase - 2 * step) / (r * r)
        for i in range(n):
            y = a * y1 + b * y2
            out[i] += y
            y2, y1 = y1, y


def biquad(x, b0, b1, b2, a0, a1, a2):
    b0, b1, b2, a1, a2 = b0 / a0, b1 / a0, b2 / a0, a1 / a0, a2 / a0
    out = []
    x1 = x2 = y1 = y2 = 0.0
    for v in x:
        y = b0 * v + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1, y2, y1 = x1, v, y1, y
        out.append(y)
    return out


def _corner(freq, q):
    w = math.tau * freq / RATE
    return math.cos(w), math.sin(w) / (2 * q)


def lowpass(x, freq, q=0.7071):
    c, al = _corner(freq, q)
    return biquad(x, (1 - c) / 2, 1 - c, (1 - c) / 2, 1 + al, -2 * c, 1 - al)


def highpass(x, freq, q=0.7071):
    c, al = _corner(freq, q)
    return biquad(x, (1 + c) / 2, -(1 + c), (1 + c) / 2, 1 + al, -2 * c, 1 - al)


def bandpass(x, freq, q):
    c, al = _corner(freq, q)
    return biquad(x, al, 0, -al, 1 + al, -2 * c, 1 - al)


def highshelf(x, freq, level):
    a = 10 ** (level / 40)
    c, al = _corner(freq, 0.7071)
    s = 2 * math.sqrt(a) * al
    return biquad(x, a * ((a + 1) + (a - 1) * c + s), -2 * a * ((a - 1) + (a + 1) * c),
                  a * ((a + 1) + (a - 1) * c - s),
                  (a + 1) - (a - 1) * c + s, 2 * ((a - 1) - (a + 1) * c), (a + 1) - (a - 1) * c - s)


# ---------------------------------------------------------------- how it is heard


def through_phone(x, corner=650):
    """What a phone speaker leaves of a sound: almost nothing under `corner`, Hz. The lift over
    1.5 kHz is the ear's own."""
    for q in (0.5412, 1.3066):
        x = highpass(x, corner, q)
    return highshelf(x, 1500, 4.0)


def loudness(x, corner=650):
    """How loud a short sound is heard, dB: the ear adds energy up over about 125 ms."""
    share = 1 - math.exp(-1 / (0.125 * RATE))
    level = loudest = 0.0
    for v in through_phone(x, corner):
        level += (v * v - level) * share
        loudest = max(loudest, level)
    return 10 * math.log10(loudest + 1e-15)


def strike_loudness(x):
    """How loud a strike itself is, dB: its first 30 ms."""
    y = through_phone(x[:round(0.030 * RATE)], 750)
    return 10 * math.log10(sum(v * v for v in y) / len(y) + 1e-15)


# ---------------------------------------------------------------- the instrument


class Instrument:
    """The wooden key. Every voice takes the note, its ring in seconds and the share of overtones."""

    def __init__(self, seed):
        self.random = random.Random(seed)

    def _grain(self, seconds, freq, q, decay):
        noise = [self.random.uniform(-1, 1) for _ in range(round(seconds * RATE))]
        return [v * math.exp(-i / (decay * RATE)) for i, v in enumerate(bandpass(noise, freq, q))]

    def _contact(self, crisp, felt, size=1.0):
        """What makes a strike a strike and not a beep: a crisp grain of a millisecond, a dull one behind."""
        out = silence(0.03)
        mix(out, self._grain(0.012, 4300 / size, 0.55, 0.0009), 0, crisp)
        return mix(out, self._grain(0.024, 1900 / size, 0.70, 0.0030), 0.0003, felt)

    def _wood(self, size, soft):
        """The key alone: four short modes of a small piece of wood. A bigger one sounds lower."""
        out = silence(0.12)
        for freq, amp, seconds in ((760, 0.55, 0.050), (1190, 1.0, 0.042), (1930, 0.62, 0.030), (3050, 0.34, 0.020)):
            ring(out, freq / size * self.random.uniform(0.98, 1.02), seconds * self.random.uniform(0.9, 1.1),
                 amp * (1 - soft * min(1, freq / 3600)), 0.0009 + 0.0012 * soft, self.random.uniform(0, 0.6))
        return mix(out, self._contact(3.4 * (1 - 0.8 * soft), 2.0 * (1 - 0.4 * soft), size))

    def knock(self, note, seconds, bright):
        return self._wood(NOTES['D6'] / NOTES[note], 0.3)

    def note(self, note, seconds, bright, attack=0.0016):
        """The tine under the key: 1 : 3 : 6.2, as a wooden bar has them; the upper ones are gone in a moment."""
        f = NOTES[note]
        low = max(0.0, (900 - f) / 400)  # a low note leans on its overtones: a phone plays them
        out = silence(seconds * 1.2 + 0.06)
        ring(out, f, seconds, 1.0, attack)
        ring(out, f * 1.0042, seconds * 0.75, 0.16, attack * 1.4, 0.9)
        ring(out, f * 2.003, seconds * (0.42 + 0.2 * low), 0.085 * bright + 0.26 * low, attack * 0.8, 0.4)
        ring(out, f * 3.03, min(seconds * 0.34, 0.18), 0.34 * bright + 0.12 * low, attack * 0.5)
        ring(out, f * 3.27, min(seconds * 0.18, 0.07), 0.10 * bright, attack * 0.5, 1.1)
        ring(out, f * 6.16, min(seconds * 0.16, 0.07), 0.22 * bright, attack * 0.3)
        mix(out, self._wood(1.0, 0.3), 0, 0.35)
        return mix(out, self._contact(2.6 * bright, 1.1), 0, 0.35)

    def matte(self, note, seconds, bright):
        return lowpass(self.note(note, seconds, 0.6 * bright), 3600)

    def muffled(self, note, seconds, bright):
        return lowpass(self.note(note, seconds, 0.4 * bright), 2200, 0.6)

    def coin(self, note, seconds, bright):
        """A small metal disc: the tine with the uneven ring of its edge."""
        f = NOTES[note]
        out = silence(seconds * 1.2 + 0.05)
        for ratio, share, amp, attack in ((1, 1, 1.0, 0.0012), (2, 0.7, 0.34, 0.0010), (2.76, 0.6, 0.30, 0.0008),
                                          (5.40, 0.34, 0.16, 0.0006)):
            ring(out, f * ratio, seconds * share, amp, attack)
        for freq, amp in ((4650, 0.10), (6120, 0.075), (7980, 0.05)):
            ring(out, freq * self.random.uniform(0.99, 1.01), 0.13, amp, 0.0005, self.random.uniform(0, 3))
        return mix(out, self._wood(0.8, 0.2), 0, 0.16)

    def thud(self, note, seconds, bright):
        """A big damped key whose pitch sags a little: "no"."""
        out = silence(0.24)
        phase = 0.0
        for i in range(len(out)):
            t = i / RATE
            phase += math.tau * NOTES[note] * 1.05 * (0.95 / 1.05) ** (t / 0.2) / RATE
            out[i] = math.exp(-6.9 * t / seconds) * min(1, t * 400) * math.sin(phase)
        ring(out, NOTES[note] * 1.498, seconds * 0.6, 0.34, 0.0018, 0.7)
        ring(out, 1130, 0.060, 0.30, 0.0012)
        ring(out, 1660, 0.040, 0.24, 0.0010)
        return lowpass(mix(out, self._grain(0.014, 1500, 0.8, 0.0028), 0, 1.1), 3000)


def in_room(x, level):
    """The first reflections of a small room: space around the sound without a tail."""
    soft = lowpass(x, 3000)
    out = list(x)
    for delay, volume in ((0.0083, 1.0), (0.0141, -0.74), (0.0227, 0.58), (0.0339, -0.4)):
        mix(out, soft, delay, volume * gain(level))
    return out


def render(name, variant):
    """The samples of one file, at its level of SCORE."""
    sound = SCORE[name]
    key = Instrument(f'{name}/{variant}')
    out = silence(sound.ms / 1000 + 0.1)
    for hit in sound.hits:
        strike = getattr(key, sound.voice)(hit.note, hit.ring / 1000, sound.bright)
        # A twin is a few cents aside: played a hair faster or slower.
        strike = _repitch(strike, (0, -7, 6)[variant])
        mix(out, strike, hit.at / 1000, gain(hit.level - strike_loudness(strike)))
    if sound.room is not None:
        out = in_room(out, sound.room)
    out = highpass(out, 180)[:round(sound.ms / 1000 * RATE)]
    fade = len(out) // 3
    for i in range(fade):
        out[len(out) - fade + i] *= 0.5 + 0.5 * math.cos(math.pi * (i + 1) / fade)
    volume = gain(SUCCESS_LEVEL + sound.level - loudness(out))
    return [v * volume for v in out]


def _repitch(x, cents):
    """`x` read faster (up) or slower (down) by `cents` hundredths of a semitone."""
    if not cents:
        return x
    step = 2 ** (cents / 1200)
    out = []
    at = 0.0
    while at < len(x) - 1:
        i = int(at)
        out.append(x[i] + (x[i + 1] - x[i]) * (at - i))
        at += step
    return out


def save(path, samples):
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b''.join(struct.pack('<h', round(v * 32767)) for v in samples))


def path_of(name, file):
    return PUSH if name == 'push' else OUT / f'{file}.wav'


def main():
    total = 0
    for name in SCORE:
        for variant, file in enumerate(files_of(name)):
            path = path_of(name, file)
            save(path, render(name, variant))
            total += path.stat().st_size
    print(f'{sum(len(files_of(name)) for name in SCORE)} files, {total / 1e6:.2f} MB')


if __name__ == '__main__':
    main()
