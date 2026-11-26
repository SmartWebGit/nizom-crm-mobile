import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_snack_bar.dart';

/// "Save · 9 of 12", pinned to the bottom of the screen. Draws nothing for a lesson the person
/// cannot edit. The button is off until something has changed, and shows a spinner while saving.
class JournalSaveBar extends ConsumerWidget {
  const JournalSaveBar({super.key, required this.groupId});

  final int groupId;

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    JournalLessonKey key,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();

    try {
      // A new teacher who teaches another group at this time: the user is asked first. If the user
      // says no, `saved` is null and nothing is shown.
      final saved = await sendWithMentorConflictCheck<bool>(
        context,
        ({required bool confirmMentorConflict}) => ref
            .read(journalDraftProvider(key).notifier)
            .save(confirmMentorConflict: confirmMentorConflict),
      );
      if (saved == true) {
        // Queued (no connection) is not "saved" yet: say so, and that it will be.
        if (ref.read(journalDraftProvider(key)).queued) {
          messenger.showWarning(l10n.journalSavedLater);
        } else {
          messenger.showSuccess(l10n.journalSaved);
        }
      }
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ref.watch(journalActiveLessonProvider(groupId)).valueOrNull;
    if (lesson == null) return const SizedBox.shrink();

    final key = (groupId: groupId, lessonId: lesson.id);
    final day = ref.watch(journalDayProvider(key)).valueOrNull;
    if (day == null || !isJournalEditable(ref, day)) {
      return const SizedBox.shrink();
    }

    final draft = ref.watch(journalDraftProvider(key));
    final counts = JournalCounts.of(
      day.students.where((s) => s.hasEntry).map(draft.attendanceOf),
    );
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenH,
            vertical: AppSpacing.s3,
          ),
          child: draft.queued
              // Waiting for a connection: the changes are safe in the phone, the button says so.
              ? AppButton(
                  label: context.l10n.journalSaveQueued(
                    counts.marked,
                    counts.total,
                  ),
                  icon: Icons.schedule_rounded,
                  variant: AppButtonVariant.outline,
                  onPressed: null,
                )
              : AppButton(
                  label: context.l10n.journalSave(counts.marked, counts.total),
                  icon: Icons.check,
                  loading: draft.saving,
                  onPressed: draft.isDirty
                      ? () => _save(context, ref, key)
                      : null,
                ),
        ),
      ),
    );
  }
}
