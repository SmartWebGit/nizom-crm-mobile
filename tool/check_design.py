#!/usr/bin/env python3
"""Checks Dart sources against the design rules (DESIGN.md, CLAUDE.md "Дизайн").

    python tool/check_design.py            # files changed against origin/main (or all, if git cannot tell)
    python tool/check_design.py --all      # every file under lib/

Exit code 1 when something is found. Allowed places for raw values: lib/core/theme/, tests, the
generated l10n files. Add `// design-ok: <reason>` at the end of a line to allow one exception.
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
    for f in targets('--all' in sys.argv):
        rel = f.relative_to(ROOT).as_posix()
        for number, line in enumerate(f.read_text(encoding='utf-8').splitlines(), 1):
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
    if problems:
        print(f'\n{problems} design problem(s). Rules: DESIGN.md. One-off exception: `// design-ok: reason`.')
        return 1
    print('design check: ok')
    return 0


if __name__ == '__main__':
    sys.exit(main())
