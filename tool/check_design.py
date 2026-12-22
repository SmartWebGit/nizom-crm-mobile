#!/usr/bin/env python3
"""Checks Dart sources against the design rules (DESIGN.md, CLAUDE.md "Дизайн").

    python tool/check_design.py            # files changed against origin/main (or all, if git cannot tell)
    python tool/check_design.py --all      # every file under lib/

Exit code 1 when something is found. Allowed places for raw values: lib/core/theme/, tests, the
generated l10n files. Add `// design-ok: <reason>` at the end of a line to allow one exception.

Counted rules (COUNT_RULES) may already have hits. They are listed in tool/check_design_baseline.txt
with their current number per file. That list only shrinks: more hits than listed fail, and fewer
hits than listed fail too, so the list is lowered in the same change that fixes a hit.
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / 'lib'

# (name, regex, message). Every regex is searched on one line at a time, comments are stripped first.
RULES = [
    ('raw-color', re.compile(r'\bColor\(\s*0x'), 'raw Color(0x...): use colorScheme or context.appColors'),
    ('named-color', re.compile(r'\bColors\.(?!transparent\b|white\b|black\b)[a-zA-Z]'),
     'Colors.<name>: use colorScheme or context.appColors'),
    ('font-size', re.compile(r'\bfontSize\s*:\s*\d'), 'fontSize: N: use a textTheme style'),
    ('gradient', re.compile(r'\b(Linear|Radial|Sweep)Gradient\b'), 'no gradients in the design'),
    ('blur', re.compile(r'\bBackdropFilter\b|\bImageFilter\.blur\b'), 'no blur/glass effects in the design'),
    ('magic-padding', re.compile(r'EdgeInsets\.(all|symmetric|only|fromLTRB)\([^)]*\b(?!(?:0|1|2|4|6|8|10|12|14|16|18|20|24|32)\b)\d+(?:\.\d+)?\b'),
     'odd spacing value: use AppSpacing (4 dp grid)'),
    ('hardcoded-text', re.compile(r"""\b(?:Text|SnackBar|Tooltip)\(\s*(?:const\s+)?['"][^'"$]*[А-Яа-яЁёҒғӢӣҚқҲҳҶҷӮӯ][^'"]*['"]"""),
     'visible Cyrillic string in code: add a key to the three ARB files (lib/l10n)'),
    ('material-icon', re.compile(r'\bIcons\.[a-z]'),
     'Material Icons.*: use LucideIcons (lucide_icons_flutter, the same icons as the web)'),
]

FEATURE_RULES = [
    ('feature-motion', re.compile(r'\b(?:Animated[A-Z]\w*|Hero\s*\(|AnimationController\b|TweenAnimationBuilder\b)'),
     'screens/features must not animate directly: use shared widgets and AppMotion'),
    ('raw-snackbar', re.compile(r'\bSnackBar\('),
     'plain SnackBar in a feature: use messenger.showSuccess / showError / showWarning / showInfo (AppToast)'),
    ('raw-sheet', re.compile(r'\bshow(?:ModalBottomSheet|DatePicker|TimePicker)\b'),
     'raw sheet or picker in a feature: use showAppSheet, AppDatePickerField or AppTimePickerField'),
    ('raw-dialog', re.compile(r'\bAlertDialog\('),
     'AlertDialog in a feature: use showConfirmDialog or a shared dialog in lib/shared/widgets'),
    ('raw-menu', re.compile(r'\bshowMenu\s*\('),
     'raw popup menu in a feature: use showAppMenu (DESIGN.md, "Компоненты")'),
    ('raw-haptics', re.compile(r'\bHapticFeedback\.'),
     'raw HapticFeedback in a feature: use AppHaptics (usually already inside the shared widget)'),
    ('raw-sound', re.compile(r'\bAppSounds\.|\bSystemSound\.|\bSoundEngine\b'),
     'sound in a feature: shared widgets play it (a toast with its `event`, a sheet, a switch; a form: '
     'invalidFormFeedback / refusedFormFeedback; DESIGN.md)'),
    ('raw-shadow', re.compile(r'\bBoxShadow\('),
     'hand-drawn shadow or edge in a feature: use AppButton, AppTile or EdgePressable'),
]

# Service fields (ID, UUID) are never shown to the user. A one-line check; the wider rule is in
# .claude/skills/build-screen/SKILL.md ("Какие поля показывать").
FEATURE_RULES.append(
    ('service-field', re.compile(r'\bText\([^;]*?(?:\$\{?\w+(?:\.\w+)*\.(?:id|uuid|\w*Id)\b|(?<!Key\()\b\w+(?:\.\w+)*\.(?:id|uuid|\w*Id)\b\s*(?:\.toString\(\)|[,)]))'),
     'an ID/UUID in visible text: service fields are never shown (build-screen skill, "Какие поля показывать")'),
)

# Shared widgets take their durations from AppMotion, so one change re-tunes every component.
SHARED_RULES = [
    ('raw-duration', re.compile(r'\bDuration\(\s*(?:milliseconds|seconds|microseconds)\s*:'),
     'raw Duration in a shared widget: use AppMotion (timers and the skeleton pulse: `// design-ok: reason`)'),
]

# Layers: features/ -> shared/ -> core/. Common code must not know a feature, or every change in a
# feature can break it. The router and lib/app/ assemble the app from features, so they may.
LAYER_RULES = [
    ('layer-import', re.compile(r"^import\s+'package:nizom_crm_mobile/features/"),
     'core/ and shared/ must not import features/: move the type to core/ or shared/, or the code to lib/app/'),
]
LAYER_SCOPES = ('lib/core/', 'lib/shared/')

# Screens and their widgets never talk HTTP: screen -> provider -> repository -> API (CLAUDE.md).
UI_RULES = [
    ('dio-in-ui', re.compile(r"^import\s+'package:dio/"),
     'dio in a screen or widget: send the request from a repository and call it through a provider'),
]
UI_SCOPE = re.compile(r'^lib/(?:features/[^/]+/presentation|shared|app)/')

# A screen or widget reaches data through a provider, never through a repository directly.
VIEW_RULES = [
    ('repository-in-view', re.compile(r'\b\w+RepositoryProvider\b'),
     'a repository read in a screen or widget: go through a provider in presentation/providers'),
]
VIEW_SCOPE = re.compile(r'^lib/features/[^/]+/presentation/(?:screens|widgets)/')

# The `{ data }` envelope is read in one place (ApiEnvelope), so "what if data is missing" is a
# visible choice at each call, not a copy of `?['data']` with its own fallback.
DATA_RULES = [
    ('raw-envelope', re.compile(r"\[\s*'data'\s*\]"),
     "manual ['data'] in a repository: use response.dataObject / dataList / page (ApiEnvelope)"),
]
DATA_SCOPE = re.compile(r'^lib/features/[^/]+/data/')
LAYER_EXCEPTIONS = ('lib/core/router/app_router.dart',)

SKIP_DIRS = ('lib/core/theme/', 'lib/l10n/')
SKIP_SUFFIXES = ('.g.dart', '.freezed.dart')


# Counted rules: a rule may have hits that are not fixed yet. The number per file may not grow, and
# the baseline file records it. Hits are checked line by line (comments and `design-ok` lines are
# skipped) or per file (length, several widgets).
BASELINE = ROOT / 'tool' / 'check_design_baseline.txt'
MAX_FILE_LINES = 300
# A visual widget, generic ones too (`class AsyncBlock<T> extends ...`). An InheritedWidget is not
# counted: it is the private channel of the widget next to it (`of(context)`), not a piece of UI,
# and moving it to a file of its own would only make that channel public.
WIDGET_CLASS = re.compile(r'^class\s+\w+(?:<[^{]*?>)?\s+extends\s+(?!Inherited)\w*Widget\b')
DATE_SOURCE = 'lib/core/utils/date.dart'


def code_lines(lines):
    """(number, code) for every line that is checked: comments are cut, `design-ok` lines are left out."""
    for number, line in enumerate(lines, 1):
        if 'design-ok' in line:
            continue
        yield number, (line if 'http' in line else re.sub(r'//.*$', '', line))


def regex_hits(regex):
    def find(_rel, lines):
        return [(n, code.strip()) for n, code in code_lines(lines) if regex.search(code)]
    return find


def file_too_long(_rel, lines):
    if len(lines) <= MAX_FILE_LINES:
        return []
    return [(1, f'{len(lines)} строк')]


def extra_widgets(_rel, lines):
    """Every widget class after the first one in the file."""
    widgets = [(n, code.strip()) for n, code in code_lines(lines) if WIDGET_CLASS.match(code)]
    return widgets[1:]


INK = re.compile(r'\b(?:InkWell|InkResponse)\(')


def ink_with_click(_rel, lines):
    """Every InkWell without its own `enableFeedback: false`: Android adds the phone's click to it."""
    source = list(code_lines(lines))
    text = ''.join(f'{code}\n' for _, code in source)
    hits = []
    for match in INK.finditer(text):
        depth, own = 1, []  # `own`: the arguments of this call, without those of the widgets inside
        for char in text[match.end():]:
            depth += (char in '([{') - (char in ')]}')
            if depth == 0:
                break
            if depth == 1:
                own.append(char)
        if not re.search(r'\benableFeedback:\s*false\b', ''.join(own)):
            hits.append((source[text.count('\n', 0, match.start())][0], match.group()))
    return hits


def in_features_or_shared(rel):
    return rel.startswith(('lib/features/', 'lib/shared/'))


# (name, applies to rel path, find(rel, lines) -> [(line, text)], message)
COUNT_RULES = [
    ('date-now', in_features_or_shared, regex_hits(re.compile(r'\bDateTime\.now\(\)')),
     'DateTime.now() on a screen or in a shared widget: dates are Dushanbe time, use dushanbeNow() '
     '(a timer or a stored timestamp: `// design-ok: reason`)'),
    ('date-tryparse', lambda rel: rel != DATE_SOURCE, regex_hits(re.compile(r'\bDateTime\.tryParse\(')),
     'DateTime.tryParse: use parseDate from core/utils/date.dart (the backend sends several formats)'),
    ('alpha-in-feature', lambda rel: rel.startswith('lib/features/'),
     regex_hits(re.compile(r'\.withValues\(\s*alpha:')),
     'withValues(alpha:) in a feature: take a colour from context.appColors (soft(tone), tile(state))'),
    ('file-length', lambda rel: True, file_too_long,
     f'the file is longer than {MAX_FILE_LINES} lines: split it by responsibility'),
    ('one-widget-per-file', in_features_or_shared, extra_widgets,
     'a second widget in the file: move it to its own file (presentation/widgets/)'),
    ('ink-click', lambda rel: True, ink_with_click,
     "InkWell with the phone's own click: add `enableFeedback: false` (the app has its own sounds)"),
]


def load_baseline():
    """{(rule, rel path): allowed count}. Lines: `rule path count`; `#` starts a comment."""
    allowed = {}
    if not BASELINE.exists():
        return allowed
    for raw in BASELINE.read_text(encoding='utf-8').splitlines():
        line = raw.strip()
        if not line or line.startswith('#'):
            continue
        rule, rel, count = line.split()
        allowed[(rule, rel)] = int(count)
    return allowed


def compare_counts(counts, allowed, scanned, exists):
    """Messages for the counted rules. `counts` maps (rule, rel) to (hits, message), `scanned` is the
    set of rel paths checked in this run, `exists(rel)` tells whether a file is still there."""
    messages = []
    for key in sorted(set(counts) | set(allowed)):
        name, rel = key
        hits, message = counts.get(key, ([], None))
        limit = allowed.get(key, 0)
        if key not in counts:
            if limit and (rel in scanned or not exists(rel)):
                reason = 'the rule no longer applies' if exists(rel) else 'the file is gone'
                messages.append(f'{rel}: [{name}] {reason}, remove its line from the baseline')
            continue
        elif len(hits) > limit:
            for number, text in hits:
                messages.append(f'{rel}:{number}: [{name}] {message}')
            messages.append(f'{rel}: [{name}] {len(hits)} found, {limit} in the baseline: fix the new ones')
        elif len(hits) < limit:
            messages.append(f'{rel}: [{name}] {len(hits)} found, {limit} in the baseline: '
                            f'lower the number in tool/check_design_baseline.txt to {len(hits)}')
    return messages


def changed_files():
    try:
        base = subprocess.run(['git', 'merge-base', 'HEAD', 'origin/main'], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()
        out = subprocess.run(['git', 'diff', '--name-only', '--diff-filter=ACMR', base], cwd=ROOT, capture_output=True, text=True, check=True).stdout
        return [ROOT / line for line in out.splitlines() if line.startswith('lib/') and line.endswith('.dart')]
    except Exception:
        return None


def targets(use_all):
    files = None if use_all else changed_files()
    if files is None:
        files = sorted(LIB.rglob('*.dart'))
    result = []
    for f in files:
        rel = f.relative_to(ROOT).as_posix()
        if rel.startswith(SKIP_DIRS) or rel.endswith(SKIP_SUFFIXES) or not f.exists():
            continue
        result.append(f)
    return result


def main():
    problems = 0
    use_all = '--all' in sys.argv
    counts = {}
    scanned = set()
    for f in targets(use_all):
        rel = f.relative_to(ROOT).as_posix()
        scanned.add(rel)
        text = f.read_text(encoding='utf-8')
        lines = text.splitlines()
        for name, applies, find, message in COUNT_RULES:
            if applies(rel):
                counts[(name, rel)] = (find(rel, lines), message)
        for number, line in enumerate(lines, 1):
            if 'design-ok' in line:
                continue
            # Strip a trailing comment, but leave lines with a URL alone (`//` inside a string).
            code = line if 'http' in line else re.sub(r'//.*$', '', line)
            rules = RULES + (FEATURE_RULES if rel.startswith('lib/features/') else []) + (SHARED_RULES if rel.startswith('lib/shared/') else [])
            if rel.startswith(LAYER_SCOPES) and rel not in LAYER_EXCEPTIONS:
                rules = rules + LAYER_RULES
            if UI_SCOPE.match(rel):
                rules = rules + UI_RULES
            if VIEW_SCOPE.match(rel):
                rules = rules + VIEW_RULES
            if DATA_SCOPE.match(rel):
                rules = rules + DATA_RULES
            for name, regex, message in rules:
                if regex.search(code):
                    print(f'{rel}:{number}: [{name}] {message}')
                    problems += 1
    messages = compare_counts(counts, load_baseline(), scanned, lambda rel: (ROOT / rel).exists())
    for message in messages:
        print(message)
    problems += len(messages)
    if problems:
        print(f'\n{problems} design problem(s). Rules: DESIGN.md. One-off exception: `// design-ok: reason`.')
        return 1
    print('design check: ok')
    return 0


if __name__ == '__main__':
    sys.exit(main())
