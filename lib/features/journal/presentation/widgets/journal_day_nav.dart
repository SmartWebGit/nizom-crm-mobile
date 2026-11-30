import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_discard_guard.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_view_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// The row under the app bar of the day (DESIGN.md, "Журнал · день"): `‹ 23 Nov` — "Day / Month"
/// — `27 Nov ›`. The side buttons step to the lesson before and after. At the edge of a month they
/// step into the next month with lessons (labelled with that month) and open its first or last
/// lesson. Leaving a lesson with unsaved changes asks first.
class JournalDayNav extends ConsumerWidget {
  const JournalDayNav({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(journalActiveMonthProvider(groupId)).valueOrNull;
    final months = ref.watch(journalMonthsProvider(groupId)).valueOrNull;
    final lessons = month == null
        ? null
        : ref
              .watch(journalLessonsProvider((groupId: groupId, month: month)))
              .valueOrNull;
    final active = ref.watch(journalActiveLessonProvider(groupId)).valueOrNull;

    final switcher = JournalViewSwitch(groupId: groupId);
    if (month == null || months == null || lessons == null || active == null) {
      return switcher;
    }

    final sorted = [...months]..sort();
    final monthIndex = sorted.indexOf(month);
    final index = lessons.indexWhere((lesson) => lesson.id == active.id);

    final _Step? previous = index > 0
        ? _Step.lesson(lessons[index - 1])
        : monthIndex > 0
        ? _Step.month(sorted[monthIndex - 1], last: true)
        : null;
    final _Step? next = index >= 0 && index < lessons.length - 1
        ? _Step.lesson(lessons[index + 1])
        : monthIndex >= 0 && monthIndex < sorted.length - 1
        ? _Step.month(sorted[monthIndex + 1], last: false)
        : null;

    return Row(
      children: [
        _StepButton(groupId: groupId, step: previous, forward: false),
        const SizedBox(width: AppSpacing.s2),
        Expanded(child: switcher),
        const SizedBox(width: AppSpacing.s2),
        _StepButton(groupId: groupId, step: next, forward: true),
      ],
    );
  }
}

/// Where a side button leads: a lesson of this month, or another month (its first or [last]
/// lesson).
class _Step {
  const _Step.lesson(JournalLesson this.lesson) : month = null, last = false;

  const _Step.month(JournalMonth this.month, {required this.last})
    : lesson = null;

  final JournalLesson? lesson;
  final JournalMonth? month;
  final bool last;

  String label(BuildContext context) {
    final l10n = context.l10n;
    final date = lesson?.date;
    if (date != null) return formatDayMonthShort(l10n, date);
    final target = month;
    return target == null ? '' : formatMonthShort(l10n, target.month);
  }
}

class _StepButton extends ConsumerWidget {
  const _StepButton({
    required this.groupId,
    required this.step,
    required this.forward,
  });

  final int groupId;
  final _Step? step;
  final bool forward;

  Future<void> _go(BuildContext context, WidgetRef ref, _Step step) async {
    if (!await confirmDiscardJournalChanges(context, ref, groupId)) return;
    final nav = ref.read(journalNavProvider(groupId).notifier);
    final lesson = step.lesson;
    if (lesson != null) {
      nav.selectLesson(lesson.id);
      return;
    }
    final month = step.month;
    if (month == null) return;
    try {
      final lessons = await ref.read(
        journalLessonsProvider((groupId: groupId, month: month)).future,
      );
      nav.selectMonth(month);
      if (lessons.isNotEmpty) {
        nav.selectLesson(step.last ? lessons.last.id : lessons.first.id);
      }
    } on Object {
      // The month opens on its default lesson; a failed load is shown by the day below.
      nav.selectMonth(month);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = step;
    final text = current?.label(context) ?? '';
    final label = forward ? '$text ›'.trim() : '‹ $text'.trim();
    return Semantics(
      label: forward ? l10n.journalNextLesson : l10n.journalPrevLesson,
      child: AppButton(
        label: label,
        variant: AppButtonVariant.outline,
        size: AppButtonSize.small,
        expanded: false,
        onPressed: current == null ? null : () => _go(context, ref, current),
      ),
    );
  }
}
