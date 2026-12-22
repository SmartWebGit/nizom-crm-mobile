"""Tests for tool/check_design.py: the counted rules and the baseline that only shrinks.

    python3 tool/test_check_design.py
"""
import importlib.util
import unittest
from pathlib import Path

_spec = importlib.util.spec_from_file_location('check_design', Path(__file__).with_name('check_design.py'))
cd = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cd)

RULE = {name: (applies, find, message) for name, applies, find, message in cd.COUNT_RULES}


def rule_hits(name, rel, text):
    _applies, find, _message = RULE[name]
    return find(rel, text.splitlines())


class LineRules(unittest.TestCase):
    def _hits(self, name, line):
        regex = next(r for n, r, _m in cd.RULES if n == name)
        return bool(regex.search(line))

    def test_material_icons_are_refused_lucide_passes(self):
        self.assertTrue(self._hits('material-icon', 'Icon(Icons.check_rounded)'))
        self.assertFalse(self._hits('material-icon', 'Icon(LucideIcons.check)'))
        self.assertFalse(self._hits('material-icon', 'class MyIcons {}'))


class FeatureRules(unittest.TestCase):
    def _hits(self, name, line):
        regex = next(r for n, r, _m in cd.FEATURE_RULES if n == name)
        return bool(regex.search(line))

    def test_sounds_only_in_shared_widgets(self):
        self.assertTrue(self._hits('raw-sound', 'AppSounds.play(AppSound.success);'))
        self.assertTrue(self._hits('raw-sound', 'SystemSound.play(SystemSoundType.click);'))
        self.assertFalse(self._hits('raw-sound', 'messenger.showSuccess(l10n.saved);'))


class CodeLines(unittest.TestCase):
    def test_comment_and_design_ok_lines_are_skipped(self):
        text = "final a = DateTime.now(); // timer\nfinal b = DateTime.now(); // design-ok: таймер\n"
        hits = rule_hits('date-now', 'lib/features/x/a.dart', text)
        self.assertEqual([number for number, _ in hits], [1])

    def test_url_line_keeps_its_comment_text(self):
        # a `//` inside a URL is not a comment, so the line is still checked
        text = "final u = 'https://x.y'; final t = DateTime.now();\n"
        self.assertEqual(len(rule_hits('date-now', 'lib/features/x/a.dart', text)), 1)


class Scopes(unittest.TestCase):
    def test_date_now_only_in_features_and_shared(self):
        applies = RULE['date-now'][0]
        self.assertTrue(applies('lib/features/journal/presentation/x.dart'))
        self.assertTrue(applies('lib/shared/widgets/x.dart'))
        self.assertFalse(applies('lib/core/auth/auth_session.dart'))

    def test_tryparse_is_allowed_only_in_the_date_helper(self):
        applies = RULE['date-tryparse'][0]
        self.assertFalse(applies(cd.DATE_SOURCE))
        self.assertTrue(applies('lib/features/journal/domain/queued_lesson.dart'))

    def test_alpha_only_in_features(self):
        applies = RULE['alpha-in-feature'][0]
        self.assertTrue(applies('lib/features/home/x.dart'))
        self.assertFalse(applies('lib/shared/widgets/x.dart'))


class FileRules(unittest.TestCase):
    def test_length_limit(self):
        at_limit = ['x'] * cd.MAX_FILE_LINES
        over = ['x'] * (cd.MAX_FILE_LINES + 1)
        self.assertEqual(cd.file_too_long('lib/a.dart', at_limit), [])
        self.assertEqual(len(cd.file_too_long('lib/a.dart', over)), 1)

    def test_only_the_second_widget_counts(self):
        text = (
            "class A extends StatelessWidget {}\n"
            "class _B extends ConsumerWidget {}\n"
            "class C extends StatefulWidget {}\n"
            "class _S extends State<A> {}\n"
        )
        hits = cd.extra_widgets('lib/features/x/a.dart', text.splitlines())
        self.assertEqual([number for number, _ in hits], [2, 3])


class WidgetClasses(unittest.TestCase):
    def test_a_generic_widget_counts(self):
        text = (
            "class AppSelect<T> extends StatelessWidget {}\n"
            "class _Sheet<T extends Object> extends StatelessWidget {}\n"
        )
        hits = cd.extra_widgets('lib/shared/widgets/a.dart', text.splitlines())
        self.assertEqual([number for number, _ in hits], [2])

    def test_an_inherited_widget_does_not_count(self):
        text = (
            "class SkeletonGroup extends StatefulWidget {}\n"
            "class _SkeletonGroupScope extends InheritedWidget {}\n"
            "class _Model extends InheritedModel<int> {}\n"
        )
        self.assertEqual(cd.extra_widgets('lib/shared/widgets/a.dart', text.splitlines()), [])


class InkClick(unittest.TestCase):
    def _lines(self, text):
        hits = cd.ink_with_click('lib/shared/widgets/a.dart', text.splitlines())
        return [number for number, _ in hits]

    def test_the_phone_click_is_refused(self):
        self.assertEqual(self._lines('a\nInkWell(\n  onTap: tap,\n  child: x,\n)\n'), [2])
        self.assertEqual(self._lines('InkResponse(onTap: tap)\n'), [1])

    def test_switched_off_passes(self):
        self.assertEqual(self._lines('InkWell(\n  enableFeedback: false,\n  onTap: tap,\n)\n'), [])

    def test_the_answer_of_an_inner_one_does_not_count(self):
        text = 'InkWell(\n  onTap: tap,\n  child: Row(children: [InkWell(enableFeedback: false)]),\n)\n'
        self.assertEqual(self._lines(text), [1])


class Baseline(unittest.TestCase):
    def test_parses_lines_and_skips_comments(self):
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'baseline.txt'
            path.write_text('# note\n\nalpha-in-feature lib/features/a.dart 2\n', encoding='utf-8')
            original = cd.BASELINE
            cd.BASELINE = path
            try:
                self.assertEqual(cd.load_baseline(), {('alpha-in-feature', 'lib/features/a.dart'): 2})
            finally:
                cd.BASELINE = original


class Compare(unittest.TestCase):
    REL = 'lib/features/a.dart'
    KEY = ('alpha-in-feature', REL)

    def run_compare(self, hits, limit, scanned=None, exists=lambda rel: True):
        counts = {self.KEY: (hits, 'msg')} if hits is not None else {}
        allowed = {self.KEY: limit} if limit is not None else {}
        return cd.compare_counts(counts, allowed, {self.REL} if scanned is None else scanned, exists)

    def test_equal_is_ok(self):
        self.assertEqual(self.run_compare([(1, 'a'), (2, 'b')], 2), [])

    def test_more_than_baseline_fails_and_lists_the_hits(self):
        messages = self.run_compare([(1, 'a'), (2, 'b'), (3, 'c')], 2)
        self.assertTrue(any('3 found, 2 in the baseline' in m for m in messages))
        self.assertTrue(any(f'{self.REL}:3:' in m for m in messages))

    def test_new_hit_without_baseline_fails(self):
        messages = self.run_compare([(5, 'a')], None)
        self.assertTrue(any('1 found, 0 in the baseline' in m for m in messages))

    def test_fewer_than_baseline_fails_so_the_list_shrinks(self):
        messages = self.run_compare([(1, 'a')], 3)
        self.assertTrue(any('lower the number' in m and 'to 1' in m for m in messages))

    def test_baseline_entry_with_no_hits_and_rule_gone_fails(self):
        messages = self.run_compare(None, 2, scanned={self.REL})
        self.assertTrue(any('remove its line' in m for m in messages))

    def test_baseline_for_a_deleted_file_fails(self):
        messages = self.run_compare(None, 1, scanned=set(), exists=lambda rel: False)
        self.assertTrue(any('the file is gone' in m for m in messages))

    def test_file_not_scanned_this_run_is_left_alone(self):
        self.assertEqual(self.run_compare(None, 2, scanned=set(), exists=lambda rel: True), [])


if __name__ == '__main__':
    unittest.main()
