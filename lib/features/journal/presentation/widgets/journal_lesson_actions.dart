import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_status.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/past_edit_reason_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The row over the students: the lesson status, "All present" and the manual "held" mark.
/// Each control shows only when the person may use it right now.
class JournalLessonActions extends ConsumerStatefulWidget {
  const JournalLessonActions({
    super.key,
    required this.groupId,
    required this.day,
  });

  final int groupId;
  final JournalDay day;

  @override
  ConsumerState<JournalLessonActions> createState() =>
      _JournalLessonActionsState();
}

class _JournalLessonActionsState extends ConsumerState<JournalLessonActions> {
  /// The "held" request is in flight; the button shows a spinner and ignores taps.
  bool _busy = false;

  JournalLessonKey get _key =>
      (groupId: widget.groupId, lessonId: widget.day.lessonId);

  Future<void> _toggleHeld() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final markHeld = widget.day.status != LessonStatus.held;

    setState(() => _busy = true);
    try {
      await ref.read(journalActionsProvider).setHeld(_key, isHeld: markHeld);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(errorMessage(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Cancels the lesson after a confirmation: the lesson and its cells go. A past lesson asks for a
  /// reason, which goes to the activity log. The strip then opens the default lesson, since this
  /// one is gone.
  Future<void> _cancel() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    String? reason;
    if (isBeforeDushanbeToday(widget.day.date)) {
      reason = await showPastEditReasonSheet(
        context,
        title: l10n.journalCancelPastLessonTitle,
        description: l10n.journalCancelPastLessonDesc,
        confirmLabel: l10n.journalCancelLessonButton,
        danger: true,
      );
      if (reason == null) return;
    } else {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.journalCancelLessonTitle,
        message: l10n.journalCancelLessonDesc,
        confirmLabel: l10n.journalCancelLessonButton,
        danger: true,
      );
      if (!confirmed) return;
    }
    if (!mounted) return;

    setState(() => _busy = true);
    try {
      await ref
          .read(journalActionsProvider)
          .cancelLesson(_key, reason: reason);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.journalLessonCancelled)),
      );
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(errorMessage(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = widget.day;
    final draft = ref.watch(journalDraftProvider(_key));

    final editable = isJournalEditable(ref, day);
    final hasUnmarked = day.students.any(
      (student) => student.hasEntry && draft.attendanceOf(student) == null,
    );
    final showMarkAll = editable && hasUnmarked;

    final isHeld = day.status == LessonStatus.held;
    final showHeldToggle = canSetJournalHeld(ref, day);
    final showCancel = canCancelJournalLesson(ref, day);

    final counts = JournalCounts.of(
      day.students.where((s) => s.hasEntry).map(draft.attendanceOf),
    );
    // With nobody marked it is "All present"; otherwise it only takes the unmarked ones.
    final markLabel = counts.marked == 0
        ? l10n.journalMarkAllPresent
        : l10n.journalMarkRestPresent;

    return Wrap(
      spacing: AppSpacing.s3,
      runSpacing: AppSpacing.s2,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (showMarkAll)
          AppButton(
            label: markLabel,
            icon: Icons.done_all,
            variant: AppButtonVariant.tonal,
            size: AppButtonSize.small,
            expanded: false,
            onPressed: () => ref
                .read(journalDraftProvider(_key).notifier)
                .markUnmarkedPresent(day.students),
          ),
        StatusBadge(label: day.status.label(l10n), tone: day.status.tone),
        if (showHeldToggle)
          AppButton(
            label: isHeld ? l10n.journalUnsetHeld : l10n.journalSetHeld,
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            expanded: false,
            loading: _busy,
            onPressed: _toggleHeld,
          ),
        if (showCancel)
          AppButton(
            label: l10n.journalCancelLessonButton,
            icon: Icons.delete_outline,
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            expanded: false,
            onPressed: _busy ? null : _cancel,
          ),
      ],
    );
  }
}
