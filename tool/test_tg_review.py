"""Tests for tool/tg_review.py: finding the strings to review, applying answers, the web match.

    python3 tool/test_tg_review.py
"""
import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

_spec = importlib.util.spec_from_file_location('tg_review', Path(__file__).with_name('tg_review.py'))
tr = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(tr)

RU = (
    '{\n'
    '\t"@@locale": "ru",\n'
    '\t"retry": "Повторить",\n'
    '\t"@retry": {"description": "Button. Tajik needs review."},\n'
    '\t"hello": "Привет, {name}",\n'
    '\t"@hello": {"description": "Greeting. Tajik needs review.", "placeholders": {"name": {"type": "String"}}},\n'
    '\t"done": "Готово",\n'
    '\t"@done": {"description": "From the web."},\n'
    '\t"close": "Закрыть",\n'
    '\t"@close": {\n'
    '\t\t"description": "A block over lines. Tajik needs review."\n'
    '\t}\n'
    '}\n'
)
TG = (
    '{\n'
    '\t"@@locale": "tg",\n'
    '\t"retry": "Аз нав кӯшиш кунед",\n'
    '\t"hello": "Салом, {name}",\n'
    '\t"done": "Тайёр",\n'
    '\t"close": "Пӯшидан"\n'
    '}\n'
)


class WithArb(unittest.TestCase):
    """Runs each test on its own copy of the two ARB files."""

    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self._tmp.name)
        (self.dir / 'app_ru.arb').write_text(RU, encoding='utf-8')
        (self.dir / 'app_tg.arb').write_text(TG, encoding='utf-8')
        self._old = tr.L10N
        tr.L10N = self.dir

    def tearDown(self):
        tr.L10N = self._old
        self._tmp.cleanup()

    def ru(self):
        return json.loads((self.dir / 'app_ru.arb').read_text(encoding='utf-8'))

    def tg(self):
        return json.loads((self.dir / 'app_tg.arb').read_text(encoding='utf-8'))

    def apply(self, decisions):
        path = self.dir / 'decisions.json'
        path.write_text(json.dumps(decisions, ensure_ascii=False), encoding='utf-8')
        return tr.main(['apply', str(path)])


class Flagged(WithArb):
    def test_only_strings_with_the_flag_wait(self):
        self.assertEqual(tr.flagged_keys(self.ru()), ['retry', 'hello', 'close'])


class Apply(WithArb):
    def test_ok_keeps_the_text_and_marks_the_string(self):
        self.assertEqual(self.apply({'retry': None}), 0)
        self.assertEqual(self.tg()['retry'], 'Аз нав кӯшиш кунед')
        self.assertIn('Tajik reviewed (', self.ru()['@retry']['description'])
        self.assertEqual(tr.flagged_keys(self.ru()), ['hello', 'close'])

    def test_a_block_over_several_lines_is_marked_too(self):
        self.assertEqual(self.apply({'close': None}), 0)
        self.assertIn('Tajik reviewed (', self.ru()['@close']['description'])
        self.assertEqual(tr.flagged_keys(self.ru()), ['retry', 'hello'])

    def test_two_space_indented_arb_is_marked_too(self):
        (self.dir / 'app_ru.arb').write_text(RU.replace('\t', '  '), encoding='utf-8')
        (self.dir / 'app_tg.arb').write_text(TG.replace('\t', '  '), encoding='utf-8')
        self.assertEqual(self.apply({'retry': None, 'close': None}), 0)
        self.assertIn('Tajik reviewed (', self.ru()['@retry']['description'])
        self.assertIn('Tajik reviewed (', self.ru()['@close']['description'])
        self.assertEqual(tr.flagged_keys(self.ru()), ['hello'])

    def test_mixed_indent_stops_at_next_top_level_key(self):
        mixed_ru = (
            '{\n'
            '  "@@locale": "ru",\n'
            '  "first": "Первый",\n'
            '  "@first": {\n'
            '    "description": "No flag here."\n'
            '  },\n'
            '\t"second": "Второй",\n'
            '\t"@second": {"description": "Still waiting. Tajik needs review."}\n'
            '}\n'
        )
        mixed_tg = '{\n  "@@locale": "tg",\n  "first": "Якум",\n  "second": "Дуюм"\n}\n'
        (self.dir / 'app_ru.arb').write_text(mixed_ru, encoding='utf-8')
        (self.dir / 'app_tg.arb').write_text(mixed_tg, encoding='utf-8')
        self.assertEqual(self.apply({'first': None}), 0)
        self.assertEqual(tr.flagged_keys(self.ru()), ['second'])

    def test_a_new_text_is_written_and_the_rest_of_the_file_stays(self):
        self.assertEqual(self.apply({'hello': 'Ассалом, "{name}"'}), 0)
        self.assertEqual(self.tg()['hello'], 'Ассалом, "{name}"')
        lines = (self.dir / 'app_tg.arb').read_text(encoding='utf-8').splitlines()
        # Same layout: tabs, the comma, the untouched lines.
        self.assertEqual(lines[2], '\t"retry": "Аз нав кӯшиш кунед",')
        self.assertEqual(lines[3], '\t"hello": "Ассалом, \\"{name}\\"",')
        self.assertEqual(lines[4], '\t"done": "Тайёр",')

    def test_a_lost_placeholder_stops_everything(self):
        self.assertEqual(self.apply({'retry': None, 'hello': 'Салом'}), 1)
        self.assertEqual(tr.flagged_keys(self.ru()), ['retry', 'hello', 'close'])
        self.assertEqual(self.tg()['hello'], 'Салом, {name}')

    def test_unknown_keys_and_empty_texts_are_refused(self):
        self.assertEqual(self.apply({'nope': None}), 1)
        self.assertEqual(self.apply({'retry': '  '}), 1)
        self.assertEqual(self.apply({'retry': 5}), 1)


class Web(WithArb):
    def setUp(self):
        super().setUp()
        self.web = self.dir / 'web'
        for lang, tree in (
            ('ru', {'common': {'retry': 'Повторить', 'ok': 'Готово'}}),
            ('tg', {'common': {'retry': 'Такрор кардан', 'ok': 'Тайёр'}}),
        ):
            folder = self.web / 'public' / 'locales' / lang
            folder.mkdir(parents=True)
            (folder / 'common.json').write_text(json.dumps(tree, ensure_ascii=False), encoding='utf-8')

    def test_web_texts_are_found_in_nested_namespaces(self):
        texts = tr.web_texts(self.web)
        self.assertEqual(texts['Повторить'], {'Такрор кардан'})
        self.assertEqual(texts['Готово'], {'Тайёр'})

    def test_sync_web_marks_only_strings_whose_tajik_is_the_webs(self):
        # Make "hello" identical to a web text: it is then the only one marked.
        (self.dir / 'app_tg.arb').write_text(TG.replace('Аз нав кӯшиш кунед', 'Такрор кардан'), encoding='utf-8')
        self.assertEqual(tr.main(['sync-web', '--web', str(self.web)]), 0)
        self.assertIn('Tajik as on the web (', self.ru()['@retry']['description'])
        self.assertEqual(tr.flagged_keys(self.ru()), ['hello', 'close'])

    def test_next_lists_strings_with_and_without_a_web_text(self):
        # "hello" and "close" are not on the web: the batch still prints them.
        self.assertEqual(tr.main(['next', '--size', '5', '--web', str(self.web)]), 0)

    def test_a_different_web_text_stays_for_the_owner(self):
        self.assertEqual(tr.main(['sync-web', '--web', str(self.web)]), 0)
        self.assertEqual(tr.flagged_keys(self.ru()), ['retry', 'hello', 'close'])


if __name__ == '__main__':
    unittest.main()
