import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_step.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_discard_guard.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "‹" or "›" next to the lesson day: to the previous or next lesson, or into the next month
/// (lesson block).
/// Asks before leaving unsaved marks; disabled when there is nowhere to go.
class JournalDayStepButton extends ConsumerWidget {
  const JournalDayStepButton({
    super.key,
    required this.groupId,
    required this.step,
    required this.forward,
  });

  final int groupId;
  final JournalDayStep? step;
  final bool forward;

  Future<void> _go(
    BuildContext context,
    WidgetRef ref,
    JournalDayStep step,
  ) async {
    if (!await confirmDiscardJournalChanges(context, ref, groupId)) return;
    final nav = ref.read(journalNavProvider(groupId).notifier);
    final lesson = step.lesson;
    if (lesson != null) {
      nav.selectLesson(lesson.id);
      return;
    }
    final period = step.period;
    if (period == null) return;
    try {
      final lessons = await ref.read(
        journalLessonsProvider((groupId: groupId, period: period)).future,
      );
      nav.selectPeriod(period);
      if (lessons.isNotEmpty) {
        nav.selectLesson(step.last ? lessons.last.id : lessons.first.id);
      }
    } on Object {
      // The period opens on its default lesson; a failed load is shown by the day below.
      nav.selectPeriod(period);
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
