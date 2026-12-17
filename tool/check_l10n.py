#!/usr/bin/env python3
"""Checks the three ARB files (lib/l10n/app_{ru,en,tg}.arb).

    python tool/check_l10n.py

1. Each file is valid JSON and all three hold the same keys: a key missing in one language
   shows nothing on screen in that language.
2. No text uses a word the glossary (docs/l10n-glossary.md) replaced: one term, one word
   in the whole app. The list is BANNED below; a new glossary rule adds a line there.

Metadata entries (`@key`, `@@locale`) are not compared: they live in the template (ru) only.
ICU case keys (`one{`, `Student{`) and placeholders (`{name}`) are not checked for words.
Exit code 1 when something is wrong.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
L10N = ROOT / 'lib' / 'l10n'
LOCALES = ('ru', 'en', 'tg')
TEMPLATE = 'ru'

# (locale, pattern, what to write instead). Patterns ignore case.
BANNED = (
    ('ru', r'учител|преподавател', 'ментор'),
    ('ru', r'студент', 'ученик'),
    ('ru', r'кабинет', 'аудитория'),
    ('ru', r'не получилось', 'не удалось'),
    ('en', r'\bteachers?\b', 'mentor'),
    ('en', r'\btill\b', 'cash desk'),
    ('en', r'\bforgiv', 'write off'),
    ('en', r'\bpayroll\b', 'salary'),
    ('en', r"couldn['’]t", 'could not'),
    ('tg', r'омӯзгор|устод', 'ментор'),
    ('tg', r'донишҷӯ', 'хонанда'),
    ('tg', r'музди меҳнат', 'маош'),
    ('tg', r'парол', 'рамз'),
    ('tg', r'аудитори', 'синфхона'),
    ('tg', r'хазина', 'касса'),
    ('tg', r'волидон', 'волидайн'),
    ('tg', r'натавонистем', '«<инфинитив> муяссар нашуд»'),
    ('tg', r'ро\s+(?:\w+\s+)?(?:карда|дошта)\s+нашуд', '«…-ро <инфинитив> муяссар нашуд»'),
    ('tg', r'\bхарҷ', 'хароҷот'),
    ('ru', r'^например,', '«Например: …» с двоеточием'),
    ('en', r'^(?:for example,|e\.g\.)', '«For example: …» with a colon'),
    ('tg', r'^масалан,', '«Масалан: …» с двоеточием'),
    ('ru', r'\.\.\.', '«…» одним символом'),
    ('en', r'\.\.\.', '«…» одним символом'),
    ('tg', r'\.\.\.', '«…» одним символом'),
)

ICU_CASE_KEY = re.compile(r'[A-Za-z0-9_=]+\{')
PLACEHOLDER = re.compile(r'(?<![A-Za-z0-9_])\{\s*\w+\s*\}')


def load(locale):
    path = L10N / f'app_{locale}.arb'
    try:
        return json.loads(path.read_text(encoding='utf-8'))
    except (OSError, json.JSONDecodeError) as error:
        print(f'{path.relative_to(ROOT)}: {error}')
        return None


def visible_text(value):
    """The words a person sees: without ICU case keys and placeholders."""
    # Placeholders first: `A{Payroll}` is ICU text, `{name}` and `other{{name}}` hold a placeholder.
    return ICU_CASE_KEY.sub('{', PLACEHOLDER.sub(' ', value))


def key_problems(data):
    keys = {locale: {key for key in data[locale] if not key.startswith('@')} for locale in LOCALES}
    template = keys[TEMPLATE]
    problems = []
    for locale in LOCALES:
        if locale == TEMPLATE:
            continue
        for key in sorted(template - keys[locale]):
            problems.append(f'app_{locale}.arb: missing key "{key}" (present in app_{TEMPLATE}.arb)')
        for key in sorted(keys[locale] - template):
            problems.append(f'app_{locale}.arb: key "{key}" is not in app_{TEMPLATE}.arb')
    return problems


def glossary_problems(data):
    problems = []
    for locale, pattern, instead in BANNED:
        regex = re.compile(rf'\w*(?:{pattern})\w*', re.IGNORECASE)
        for key, value in data[locale].items():
            if key.startswith('@') or not isinstance(value, str):
                continue
            match = regex.search(visible_text(value))
            if match:
                problems.append(
                    f'app_{locale}.arb: "{key}" has "{match.group(0)}", '
                    f'glossary says {instead} (docs/l10n-glossary.md)'
                )
    return problems


def main():
    data = {locale: load(locale) for locale in LOCALES}
    if any(value is None for value in data.values()):
        return 1
    problems = key_problems(data) + glossary_problems(data)
    for problem in problems:
        print(problem)
    if problems:
        return 1
    count = sum(1 for key in data[TEMPLATE] if not key.startswith('@'))
    print(f'l10n check: ok ({count} keys in {", ".join(LOCALES)}, glossary terms ok)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
