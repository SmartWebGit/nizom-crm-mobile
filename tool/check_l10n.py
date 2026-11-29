#!/usr/bin/env python3
"""Checks that the three ARB files (lib/l10n/app_{ru,en,tg}.arb) are valid JSON and hold the same keys.

    python tool/check_l10n.py

A key missing in one language shows nothing on screen in that language, so CI stops on it.
Metadata entries (`@key`, `@@locale`) are not compared: they live in the template (ru) only.
Exit code 1 when something is wrong.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
L10N = ROOT / 'lib' / 'l10n'
LOCALES = ('ru', 'en', 'tg')
TEMPLATE = 'ru'


def load_keys(locale):
    path = L10N / f'app_{locale}.arb'
    try:
        data = json.loads(path.read_text(encoding='utf-8'))
    except (OSError, json.JSONDecodeError) as error:
        print(f'{path.relative_to(ROOT)}: {error}')
        return None
    return {key for key in data if not key.startswith('@')}


def main():
    keys = {locale: load_keys(locale) for locale in LOCALES}
    if any(value is None for value in keys.values()):
        return 1
    template = keys[TEMPLATE]
    failed = False
    for locale in LOCALES:
        if locale == TEMPLATE:
            continue
        missing = sorted(template - keys[locale])
        extra = sorted(keys[locale] - template)
        for key in missing:
            print(f'app_{locale}.arb: missing key "{key}" (present in app_{TEMPLATE}.arb)')
        for key in extra:
            print(f'app_{locale}.arb: key "{key}" is not in app_{TEMPLATE}.arb')
        failed = failed or bool(missing or extra)
    if failed:
        return 1
    print(f'l10n check: ok ({len(template)} keys in {", ".join(LOCALES)})')
    return 0


if __name__ == '__main__':
    sys.exit(main())
