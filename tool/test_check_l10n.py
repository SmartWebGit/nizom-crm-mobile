"""Tests for tool/check_l10n.py: same keys in three languages, glossary words.

    python3 tool/test_check_l10n.py
"""
import importlib.util
import unittest
from pathlib import Path

_spec = importlib.util.spec_from_file_location('check_l10n', Path(__file__).with_name('check_l10n.py'))
cl = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cl)


def arb(ru, en, tg):
    return {'ru': {'@@locale': 'ru', **ru}, 'en': {'@@locale': 'en', **en}, 'tg': {'@@locale': 'tg', **tg}}


class KeyTests(unittest.TestCase):
    def test_same_keys_pass(self):
        data = arb({'a': 'А'}, {'a': 'A'}, {'a': 'А'})
        self.assertEqual(cl.key_problems(data), [])

    def test_missing_and_extra_keys_reported(self):
        data = arb({'a': 'А', 'b': 'Б'}, {'a': 'A'}, {'a': 'А', 'c': 'В'})
        problems = cl.key_problems(data)
        self.assertTrue(any('app_en.arb: missing key "b"' in p for p in problems))
        self.assertTrue(any('app_tg.arb: key "c" is not in' in p for p in problems))

    def test_metadata_is_not_a_key(self):
        data = arb({'a': 'А', '@a': {'description': 'x'}}, {'a': 'A'}, {'a': 'А'})
        self.assertEqual(cl.key_problems(data), [])


class GlossaryTests(unittest.TestCase):
    def test_banned_word_reported_with_the_right_one(self):
        data = arb({'t': 'Учитель занят'}, {'t': 'The mentor is busy'}, {'t': 'Ментор банд аст'})
        problems = cl.glossary_problems(data)
        self.assertEqual(len(problems), 1)
        self.assertIn('"t" has "Учитель"', problems[0])
        self.assertIn('ментор', problems[0])

    def test_icu_case_keys_and_placeholders_are_skipped(self):
        data = arb(
            {'e': '{key, select, PayrollStatus_Paid{Выплачена} other{{key}}}'},
            {'e': '{key, select, TaskCategory_Teachers{Mentors} other{{teacher}}}'},
            {'e': 'Ментор: {name}'},
        )
        self.assertEqual(cl.glossary_problems(data), [])

    def test_word_inside_icu_text_is_checked(self):
        data = arb({'e': 'x'}, {'e': '{key, select, A{Payroll} other{{key}}}'}, {'e': 'x'})
        self.assertEqual(len(cl.glossary_problems(data)), 1)

    def test_tajik_failed_object_with_passive_is_reported(self):
        data = arb({'e': 'x'}, {'e': 'x'}, {'e': 'Гурӯҳро нест карда нашуд'})
        self.assertEqual(len(cl.glossary_problems(data)), 1)
        data = arb({'e': 'x'}, {'e': 'x'}, {'e': 'Гурӯҳро нест кардан муяссар нашуд'})
        self.assertEqual(cl.glossary_problems(data), [])

    def test_example_hint_needs_a_colon(self):
        data = arb({'h': 'Например, 6'}, {'h': 'E.g. Biology'}, {'h': 'Масалан, 6'})
        self.assertEqual(len(cl.glossary_problems(data)), 3)
        data = arb({'h': 'Например: 6'}, {'h': 'For example: 6'}, {'h': 'Масалан: 6'})
        self.assertEqual(cl.glossary_problems(data), [])

    def test_three_dots_are_reported(self):
        data = arb({'s': 'Поиск...'}, {'s': 'Search…'}, {'s': 'Ҷустуҷӯ…'})
        problems = cl.glossary_problems(data)
        self.assertEqual(len(problems), 1)
        self.assertIn('app_ru.arb', problems[0])

    def test_word_boundaries_in_english(self):
        data = arb({'s': 'Касса'}, {'s': 'Until today'}, {'s': 'Касса'})
        self.assertEqual(cl.glossary_problems(data), [])

    def test_real_files_pass(self):
        data = {locale: cl.load(locale) for locale in cl.LOCALES}
        self.assertEqual(cl.key_problems(data) + cl.glossary_problems(data), [])


if __name__ == '__main__':
    unittest.main()
