import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_lesson_check.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_lessons_skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// Marks several past lessons of the month (the lesson block) as held in one go: a checkbox per
/// lesson. Every lesson that can be marked starts checked (the usual case is "everything that has taken place");
/// the person unticks the ones that did not happen.
class JournalHeldSheet extends ConsumerStatefulWidget {
  const JournalHeldSheet({
    super.key,
    required this.groupId,
    required this.period,
  });

  final int groupId;
  final JournalPeriod period;

  /// Lessons the person may mark now: the server allows it for this lesson, its day has come,
  /// and it is not marked yet.
  static List<JournalLesson> candidatesOf(List<JournalLesson> lessons) => [
    for (final lesson in lessons)
      if (lesson.canSetHeld &&
          lesson.date != null &&
          !lesson.isInFuture &&
          lesson.status != LessonStatus.held)
        lesson,
  ];

  static Future<void> show(
    BuildContext context, {
    required int groupId,
    required JournalPeriod period,
  }) {
    return showAppSheet<void>(
      context,
      builder: (_) => JournalHeldSheet(groupId: groupId, period: period),
    );
  }

  @override
  ConsumerState<JournalHeldSheet> createState() => _JournalHeldSheetState();
}

class _JournalHeldSheetState extends ConsumerState<JournalHeldSheet> {
  /// `null` until the person touches a checkbox; then the set of ids that stay checked.
  Set<int>? _picked;
  bool _busy = false;

  JournalPeriodKey get _key => (groupId: widget.groupId, period: widget.period);

  /// The checked ids among the candidates. A lesson that left the list is dropped from the set.
  Set<int> _checkedIn(List<JournalLesson> candidates) {
    final all = {for (final lesson in candidates) lesson.id};
    final picked = _picked;
    return picked == null ? all : picked.intersection(all);
  }

  void _toggle(int id, Set<int> checked) {
    final next = {...checked};
    if (!next.remove(id)) next.add(id);
    setState(() => _picked = next);
  }

  Future<void> _submit(Set<int> ids) async {
    if (_busy || ids.isEmpty) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _busy = true);
    try {
      await ref.read(journalActionsProvider).markHeldBulk(ids.toList());
      messenger.showSuccess(
        l10n.journalHeldBulkDone(ids.length),
        event: ToastEvent.lessonDone,
      );
      navigator.pop();
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lessons = ref.watch(journalLessonsProvider(_key));

    return AppSheetFrame(
      title: l10n.journalUnmarkedTitle,
      subtitle: l10n.journalUnmarkedNote,
      gap: AppSpacing.s3,
      child: lessons.when(
        loading: () => const JournalHeldLessonsSkeleton(),
        error: (error, _) => ErrorState(
          message: errorMessage(l10n, error),
          onRetry: () => ref.invalidate(journalLessonsProvider(_key)),
        ),
        data: (all) => _dataBody(context, all),
      ),
    );
  }

  Widget _dataBody(BuildContext context, List<JournalLesson> all) {
    final l10n = context.l10n;
    final candidates = JournalHeldSheet.candidatesOf(all);
    if (candidates.isEmpty) {
      return EmptyState(
        message: l10n.journalMarkHeldEmpty,
        icon: LucideIcons.calendarCheck,
        // Already on the white sheet.
        framed: false,
      );
    }

    final checked = _checkedIn(candidates);
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.5;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxListHeight),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: candidates.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s1h),
            itemBuilder: (context, index) {
              final lesson = candidates[index];
              return JournalHeldLessonCheck(
                lesson: lesson,
                checked: checked.contains(lesson.id),
                onTap: _busy ? null : () => _toggle(lesson.id, checked),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        AppButton(
          label: l10n.journalMarkHeldSubmit(checked.length),
          icon: LucideIcons.check,
          variant: AppButtonVariant.success,
          loading: _busy,
          onPressed: checked.isEmpty || _busy ? null : () => _submit(checked),
        ),
      ],
    );
  }
}
