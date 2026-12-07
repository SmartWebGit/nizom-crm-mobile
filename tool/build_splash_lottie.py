#!/usr/bin/env python3
"""Builds the splash animation assets/brand/splash.json (Lottie) from the wordmark SVG.

Run from the repository root:  python tool/build_splash_lottie.py
Standard library only. Re-run it whenever assets/brand/src/nizom-logo.svg or TIMELINE below
changes; the app plays the JSON with the `lottie` package (lib/shared/widgets/brand_splash.dart).

The word "nizom" assembles itself in about a second (DESIGN.md, "Заставка"):
the n grows from its baseline, the graduation cap falls onto it and both go down like a pressed
button, the tassel swings, i z o m rise one after another, the dot of the i pops, the book in the
o opens and its two leaves draw themselves. The first frame is empty, like the native launch
screen; the last frame is the whole logo, as assets/brand/nizom_logo.png on the login screen.

The parts are read from the SVG by id (cap-board, cap-band, cap-cord, cap-tassel, cap-gap, n,
i-dot, i-stem, z, o, book-left, book-right, leaves, m): keep the ids when the logo changes.
Supported SVG: <path> with M L H V C Q A Z (and lower case), <circle>, linear gradients in
userSpaceOnUse, solid fills, one stroked group (the leaves).
"""
import json
import math
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'assets' / 'brand' / 'src' / 'nizom-logo.svg'
OUTPUT = ROOT / 'assets' / 'brand' / 'splash.json'
NS = '{http://www.w3.org/2000/svg}'

FPS = 60
END_MS = 1050

# The canvas: the word in the middle, with room above it for the falling cap.
WIDTH, HEIGHT = 1000, 560

# Easing curves (x1, y1, x2, y2), the same as AppMotion (lib/core/theme/app_motion.dart).
CURVE = (0.215, 0.61, 0.355, 1.0)  # AppMotion.curve = Curves.easeOutCubic
FADE = (0.0, 0.0, 0.58, 1.0)  # AppMotion.fadeCurve and pressCurve = Curves.easeOut
FALL = (0.42, 0.0, 1.0, 1.0)  # Curves.easeIn: speeds up like a falling thing
SWING = (0.42, 0.0, 0.58, 1.0)  # AppMotion.shakeCurve = Curves.easeInOut
POP = (0.2, 0.9, 0.3, 1.08)  # AppMotion.popCurve
SHEET = (0.22, 1.0, 0.36, 1.0)  # AppMotion.sheetCurve
LINEAR = (0.0, 0.0, 1.0, 1.0)

# What moves when, in milliseconds. A track is a list of (ms, value, curve): the curve eases the
# way from that key to the next one, so the last key has none.
RISE = 48  # 12 dp at the 220 dp wide logo (AppMotion.enterShift)
PRESS = 10  # the cap lands and n goes down 2.5 dp, like a pressed button
PRESS_MS = 70  # AppMotion.press
LETTERS = {'i-stem': 280, 'z': 325, 'o': 370, 'm': 415}  # AppMotion.stagger apart
LETTER_MS = 220  # AppMotion.fade
LAND = 480  # the cap touches the n

TIMELINE = {
    'n.opacity': [(0, 0, LINEAR), (120, 100, None)],
    'n.grow': [(0, 0, CURVE), (300, 100, None)],
    'n.press': [(LAND, 0, FADE), (LAND + PRESS_MS, PRESS, FADE), (LAND + 2 * PRESS_MS, 0, None)],
    'cap.opacity': [(200, 0, LINEAR), (280, 100, None)],
    'cap.drop': [(200, -150, FALL), (LAND, 0, FADE), (LAND + PRESS_MS, PRESS, FADE),
                 (LAND + 2 * PRESS_MS, 0, None)],
    'cap.tilt': [(200, -14, FALL), (LAND, 0, None)],
    'cap.squash.x': [(LAND, 100, FADE), (LAND + PRESS_MS, 106, POP), (LAND + 220, 100, None)],
    'cap.squash.y': [(LAND, 100, FADE), (LAND + PRESS_MS, 90, POP), (LAND + 220, 100, None)],
    'tassel.swing': [(200, 0, CURVE), (LAND, 12, SWING), (LAND + 100, -14, SWING),
                     (LAND + 220, 8, SWING), (LAND + 340, -4, SWING), (LAND + 460, 0, None)],
    'i-dot.opacity': [(560, 0, LINEAR), (620, 100, None)],
    'i-dot.scale': [(560, 0, POP), (760, 100, None)],
    'book.opacity': [(620, 0, LINEAR), (700, 100, None)],
    'book.open': [(620, 0, SHEET), (880, 100, None)],
    'leaves.draw': [(760, 0, CURVE), (1000, 100, None)],
}

# Pivots in SVG units: where each part turns, scales or grows from.
N_BASE = (430.5, 605.5)  # bottom middle of the n
CAP_PIVOT = (400, 455)  # bottom middle of the cap's band: it sits on the n there
TASSEL_TOP = (329, 414)  # top of the cord
I_DOT = (566.5, 412.5)
BOOK_SPINE = {'book-left': (860.5, 542), 'book-right': (866.5, 542)}


# --- SVG paths to cubic segments -------------------------------------------------------------

def tokens(d):
    return re.findall(r'[MmLlHhVvCcQqAaZz]|[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?', d)


def arc_to_cubics(p0, rx, ry, angle, large, sweep, p1):
    """SVG arc as cubic segments (SVG 1.1, appendix F.6), at most 90 degrees each."""
    if rx == 0 or ry == 0 or p0 == p1:
        return [(p0, p0, p1, p1)]
    phi = math.radians(angle)
    cos, sin = math.cos(phi), math.sin(phi)
    dx, dy = (p0[0] - p1[0]) / 2, (p0[1] - p1[1]) / 2
    x1, y1 = cos * dx + sin * dy, -sin * dx + cos * dy
    rx, ry = abs(rx), abs(ry)
    scale = x1 * x1 / (rx * rx) + y1 * y1 / (ry * ry)
    if scale > 1:
        rx, ry = rx * math.sqrt(scale), ry * math.sqrt(scale)
    num = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1
    den = rx * rx * y1 * y1 + ry * ry * x1 * x1
    coef = math.sqrt(max(0.0, num / den))
    if large == sweep:
        coef = -coef
    cx1, cy1 = coef * rx * y1 / ry, -coef * ry * x1 / rx
    cx = cos * cx1 - sin * cy1 + (p0[0] + p1[0]) / 2
    cy = sin * cx1 + cos * cy1 + (p0[1] + p1[1]) / 2

    def turn(u, v):
        return math.atan2(u[0] * v[1] - u[1] * v[0], u[0] * v[0] + u[1] * v[1])

    start = ((x1 - cx1) / rx, (y1 - cy1) / ry)
    end = ((-x1 - cx1) / rx, (-y1 - cy1) / ry)
    theta = turn((1, 0), start)
    delta = turn(start, end)
    if not sweep and delta > 0:
        delta -= 2 * math.pi
    elif sweep and delta < 0:
        delta += 2 * math.pi
    count = max(1, math.ceil(abs(delta) / (math.pi / 2) - 1e-9))
    step = delta / count
    k = 4 / 3 * math.tan(step / 4)

    def point(x, y):
        return (cx + rx * cos * x - ry * sin * y, cy + rx * sin * x + ry * cos * y)

    out = []
    for index in range(count):
        a1 = theta + index * step
        a2 = a1 + step
        e1, e2 = (math.cos(a1), math.sin(a1)), (math.cos(a2), math.sin(a2))
        out.append((
            point(*e1),
            point(e1[0] - k * e1[1], e1[1] + k * e1[0]),
            point(e2[0] + k * e2[1], e2[1] - k * e2[0]),
            point(*e2),
        ))
    out[0] = (p0, *out[0][1:])
    out[-1] = (*out[-1][:3], p1)
    return out


def subpaths(d):
    """Path data as [(segments, closed)], every segment a cubic (p0, c1, c2, p3)."""
    items = tokens(d)
    result, segments = [], []
    current = start = (0.0, 0.0)
    command = None
    position = 0

    def number():
        nonlocal position
        position += 1
        return float(items[position - 1])

    def finish(closed):
        nonlocal segments
        if segments:
            result.append((segments, closed))
        segments = []

    while position < len(items):
        if re.match(r'[A-Za-z]', items[position]):
            command = items[position]
            position += 1
        relative = command.islower()
        kind = command.upper()
        base = current if relative else (0.0, 0.0)
        if kind == 'M':
            finish(False)
            current = start = (base[0] + number(), base[1] + number())
            command = 'l' if relative else 'L'
        elif kind == 'Z':
            if math.dist(current, start) > 0.05:
                segments.append((current, current, start, start))
            elif segments:
                last = segments[-1]
                segments[-1] = (last[0], last[1], last[2], start)
            current = start
            finish(True)
        elif kind in 'LHV':
            if kind == 'L':
                target = (base[0] + number(), base[1] + number())
            elif kind == 'H':
                target = ((current[0] if relative else 0) + number(), current[1])
            else:
                target = (current[0], (current[1] if relative else 0) + number())
            segments.append((current, current, target, target))
            current = target
        elif kind == 'C':
            c1 = (base[0] + number(), base[1] + number())
            c2 = (base[0] + number(), base[1] + number())
            target = (base[0] + number(), base[1] + number())
            segments.append((current, c1, c2, target))
            current = target
        elif kind == 'Q':
            q = (base[0] + number(), base[1] + number())
            target = (base[0] + number(), base[1] + number())
            c1 = (current[0] + 2 / 3 * (q[0] - current[0]), current[1] + 2 / 3 * (q[1] - current[1]))
            c2 = (target[0] + 2 / 3 * (q[0] - target[0]), target[1] + 2 / 3 * (q[1] - target[1]))
            segments.append((current, c1, c2, target))
            current = target
        elif kind == 'A':
            rx, ry, angle = number(), number(), number()
            large, sweep = number() != 0, number() != 0
            target = (base[0] + number(), base[1] + number())
            segments.extend(arc_to_cubics(current, rx, ry, angle, large, sweep, target))
            current = target
        else:
            raise ValueError(f'unsupported path command {command}')
    finish(False)
    return result


# --- Lottie building blocks ------------------------------------------------------------------

def r2(value):
    return round(value, 2)


def static(value):
    return {'a': 0, 'k': value}


def frame(ms):
    return round(ms * FPS / 1000, 3)


def track(keys, value=lambda v: [v]):
    """An animated property from (ms, value, curve) keys."""
    out = []
    for ms, v, curve in keys:
        key = {'t': frame(ms), 's': value(v)}
        if curve is not None:
            x1, y1, x2, y2 = curve
            key['o'] = {'x': [x1], 'y': [y1]}
            key['i'] = {'x': [x2], 'y': [y2]}
        out.append(key)
    return {'a': 1, 'k': out}


def shape(segments, closed):
    vertices = [s[0] for s in segments]
    outs = [(s[1][0] - s[0][0], s[1][1] - s[0][1]) for s in segments]
    ins = [(0.0, 0.0)] * len(segments)
    for index, s in enumerate(segments[:-1]):
        ins[index + 1] = (s[2][0] - s[3][0], s[2][1] - s[3][1])
    last = segments[-1]
    if closed:
        ins[0] = (last[2][0] - last[3][0], last[2][1] - last[3][1])
    else:
        vertices.append(last[3])
        outs.append((0.0, 0.0))
        ins.append((last[2][0] - last[3][0], last[2][1] - last[3][1]))
    as_list = lambda points: [[r2(x), r2(y)] for x, y in points]  # noqa: E731
    return {'ty': 'sh', 'ks': static({'i': as_list(ins), 'o': as_list(outs), 'v': as_list(vertices), 'c': closed})}


def hex_rgb(color):
    color = color.lstrip('#')
    return [round(int(color[i:i + 2], 16) / 255, 4) for i in (0, 2, 4)]


def paint(svg, paint_ref, rule=1, stroke=None):
    """A Lottie fill or stroke for an SVG paint: a color or url(#gradient)."""
    if paint_ref.startswith('url('):
        gradient = svg.gradients[paint_ref[5:-1]]
        colors = [part for offset, color in gradient['stops'] for part in [offset, *hex_rgb(color)]]
        item = {
            'ty': 'gs' if stroke else 'gf', 'o': static(100), 't': 1,
            's': static([gradient['x1'], gradient['y1']]), 'e': static([gradient['x2'], gradient['y2']]),
            'g': {'p': len(gradient['stops']), 'k': static(colors)},
        }
    else:
        item = {'ty': 'st' if stroke else 'fl', 'o': static(100), 'c': static([*hex_rgb(paint_ref), 1])}
    if stroke:
        item.update({'w': static(stroke), 'lc': 2, 'lj': 2, 'ml': 4})
    else:
        item['r'] = rule
    return item


IDENTITY = {
    'ty': 'tr', 'p': static([0, 0]), 'a': static([0, 0]), 's': static([100, 100]),
    'r': static(0), 'o': static(100), 'sk': static(0), 'sa': static(0),
}


def group(name, items):
    return {'ty': 'gr', 'nm': name, 'it': [*items, IDENTITY]}


class Svg:
    """The parts of the wordmark SVG that the animation needs."""

    def __init__(self, path):
        self.root = ET.parse(path).getroot()
        self.gradients = {}
        for gradient in self.root.iter(f'{NS}linearGradient'):
            self.gradients[gradient.get('id')] = {
                **{key: float(gradient.get(key, '0')) for key in ('x1', 'y1', 'x2', 'y2')},
                'stops': [(float(stop.get('offset')), stop.get('stop-color')) for stop in gradient.iter(f'{NS}stop')],
            }
        self.by_id = {element.get('id'): element for element in self.root.iter() if element.get('id')}
        self.parent = {child: parent for parent in self.root.iter() for child in parent}

    def element(self, part):
        if part not in self.by_id:
            raise SystemExit(f'{SOURCE.name}: no element with id="{part}"')
        return self.by_id[part]

    def attribute(self, element, name):
        """An attribute of the element or of the nearest group that sets it."""
        while element is not None:
            if element.get(name):
                return element.get(name)
            element = self.parent.get(element)
        return None

    def paths(self, part):
        element = self.element(part)
        elements = [element] if element.tag != f'{NS}g' else list(element.iter(f'{NS}path'))
        return [(e, subpaths(e.get('d'))) for e in elements]

    def ink(self):
        """Bounding box of every vertex of the visible parts."""
        points = []
        for part in ('cap-board', 'cap-band', 'cap-cord', 'cap-tassel', 'n', 'i-stem', 'z', 'o', 'm'):
            for _, pieces in self.paths(part):
                points += [s[0] for segments, _ in pieces for s in segments]
        dot = self.element('i-dot')
        cx, cy, r = (float(dot.get(key)) for key in ('cx', 'cy', 'r'))
        points += [(cx - r, cy - r), (cx + r, cy + r)]
        xs, ys = [p[0] for p in points], [p[1] for p in points]
        return min(xs), min(ys), max(xs), max(ys)


def filled(svg, part):
    """The part's paths with their fill.

    A <g> is filled once as a whole: overlapping paths (the two arches of the m) then show no
    darker seam while the layer fades in. A single path keeps its own paint.
    """
    element = svg.element(part)
    rule = 2 if svg.attribute(element, 'fill-rule') == 'evenodd' else 1
    if element.tag == f'{NS}g':
        items = [shape(segments, closed) for _, pieces in svg.paths(part) for segments, closed in pieces]
        return [group(part, [*items, paint(svg, svg.attribute(element, 'fill'), rule)])]
    groups = []
    for path, pieces in svg.paths(part):
        items = [shape(segments, closed) for segments, closed in pieces]
        groups.append(group(part, [*items, paint(svg, svg.attribute(path, 'fill'), rule)]))
    return groups


def main():
    svg = Svg(SOURCE)
    left, top, right, bottom = svg.ink()
    ox, oy = WIDTH / 2 - (left + right) / 2, HEIGHT / 2 - (top + bottom) / 2
    end = frame(END_MS)

    def at(point, dx=0.0, dy=0.0):
        return [r2(point[0] + ox + dx), r2(point[1] + oy + dy), 0]

    def transform(anchor=(0.0, 0.0), position=None, scale=None, rotation=None, opacity=None):
        return {
            'a': static([anchor[0], anchor[1], 0]),
            'p': position or static(at(anchor)),
            's': scale or static([100, 100, 100]),
            'r': rotation or static(0),
            'o': opacity or static(100),
        }

    def layer(index, name, ks, shapes=None, parent=None, matte=None, is_matte=False):
        item = {'ddd': 0, 'ind': index, 'ty': 4 if shapes is not None else 3, 'nm': name, 'sr': 1,
                'ks': ks, 'ao': 0, 'ip': 0, 'op': end + 1, 'st': 0, 'bm': 0}
        if shapes is not None:
            item['shapes'] = shapes
        if parent:
            item['parent'] = parent
        if matte:
            item['tt'] = matte  # this layer is cut by the layer right above it
        if is_matte:
            item['td'] = 1  # used as a matte only, never drawn
        return item

    t = TIMELINE
    cap_children = static([0, 0])  # children of the cap null sit at its origin
    child = {'a': static([0, 0, 0]), 'p': cap_children, 's': static([100, 100, 100]), 'r': static(0)}
    layers = [
        layer(1, 'cap', transform(
            CAP_PIVOT,
            position=track(t['cap.drop'], lambda dy: at(CAP_PIVOT, dy=dy)),
            scale=track([(ms, (v, t['cap.squash.y'][i][1]), c) for i, (ms, v, c) in enumerate(t['cap.squash.x'])],
                        lambda v: [v[0], v[1], 100]),
            rotation=track(t['cap.tilt']),
        )),
        layer(2, 'tassel', {**child, 'a': static([*TASSEL_TOP, 0]), 'p': static([*TASSEL_TOP, 0]),
                            'r': track(t['tassel.swing']), 'o': track(t['cap.opacity'])},
              filled(svg, 'cap-cord') + filled(svg, 'cap-tassel'), parent=1),
        layer(3, 'cap-board', {**child, 'o': track(t['cap.opacity'])}, filled(svg, 'cap-board'), parent=1),
        layer(4, 'cap-band', {**child, 'o': track(t['cap.opacity'])}, filled(svg, 'cap-band'), parent=1),
        # Cuts the gap around the band out of the n below it (an alpha inverted track matte: Lottie
        # masks cannot grow by a stroke). It moves with the cap, so the n is whole until it lands.
        layer(5, 'cap-gap', {**child, 'o': static(100)}, [group('cap-gap', [
            shape(segments, closed) for segments, closed in subpaths(svg.element('cap-gap').get('d'))
        ] + [paint(svg, '#000000'), paint(svg, '#000000', stroke=17)])], parent=1, is_matte=True),
        layer(6, 'n', transform(
            N_BASE,
            position=track(t['n.press'], lambda dy: at(N_BASE, dy=dy)),
            scale=track(t['n.grow'], lambda v: [100, v, 100]),
            opacity=track(t['n.opacity']),
        ), filled(svg, 'n'), matte=2),
        layer(7, 'i-dot', transform(
            I_DOT, scale=track(t['i-dot.scale'], lambda v: [v, v, 100]), opacity=track(t['i-dot.opacity']),
        ), [group('i-dot', [
            {'ty': 'el', 'p': static(list(I_DOT)), 's': static([45, 45]), 'd': 1},
            paint(svg, svg.attribute(svg.element('i-dot'), 'fill')),
        ])]),
    ]
    dot = svg.element('i-dot')
    radius = float(dot.get('r'))
    layers[-1]['shapes'][0]['it'][0]['s'] = static([2 * radius, 2 * radius])
    for index, (part, start) in enumerate(LETTERS.items(), start=8):
        keys = [(start, RISE, FADE), (start + LETTER_MS, 0, None)]
        layers.append(layer(index, part, transform(
            position=track(keys, lambda dy: at((0, 0), dy=dy)),
            opacity=track([(start, 0, FADE), (start + LETTER_MS, 100, None)]),
        ), filled(svg, part)))
    for index, (part, spine) in enumerate(BOOK_SPINE.items(), start=12):
        layers.append(layer(index, part, transform(
            spine, scale=track(t['book.open'], lambda v: [v, 100, 100]), opacity=track(t['book.opacity']),
        ), filled(svg, part)))
    leaves = svg.element('leaves')
    strokes = [shape(segments, closed) for _, pieces in svg.paths('leaves') for segments, closed in pieces]
    layers.append(layer(14, 'leaves', transform(), [group('leaves', [
        *strokes,
        {'ty': 'tm', 's': static(0), 'e': track(t['leaves.draw']), 'o': static(0), 'm': 1},
        paint(svg, leaves.get('stroke'), stroke=float(leaves.get('stroke-width'))),
    ])]))

    animation = {
        'v': '5.7.0', 'nm': 'nizom splash', 'fr': FPS, 'ip': 0, 'op': end,
        'w': WIDTH, 'h': HEIGHT, 'ddd': 0, 'assets': [], 'layers': layers,
    }
    OUTPUT.write_text(json.dumps(animation, separators=(',', ':')) + '\n', encoding='utf-8')
    print(f'{OUTPUT.relative_to(ROOT)}: {OUTPUT.stat().st_size // 1024} KB, {END_MS} ms, '
          f'ink {right - left:.0f}x{bottom - top:.0f} of {WIDTH}x{HEIGHT}')


if __name__ == '__main__':
    main()
