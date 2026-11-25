import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

import 'journal_mentor_picker.dart';

/// The exam switch and the teacher of the lesson. Both change the draft and go with the next save.
/// Shown only to a person who may edit the lesson; the teacher field only to staff.
class JournalLessonSettings extends ConsumerWidget {
  const JournalLessonSettings({
    super.key,
    required this.groupId,
    required this.day,
  });

  final int groupId;
  final JournalDay day;

  JournalLessonKey get _key => (groupId: groupId, lessonId: day.lessonId);

  /// Switching the exam on or off changes the scale of the grades. With grades already on the
  /// lesson the change needs a confirmation: they are reset.
  Future<void> _toggleExam(
    BuildContext context,
    WidgetRef ref, {
    required bool exam,
  }) async {
    final l10n = context.l10n;
    final draft = ref.read(journalDraftProvider(_key));
    final target = exam ? LessonType.exam : LessonType.regular;
    final current = draft.lessonType ?? day.type;

    final gradedCount = day.students
        .where((student) => (draft.gradeOf(student) ?? 0) > 0)
        .length;
    if (gradedCount > 0) {
      final confirmed = await showConfirmDialog(
        context,
        title: exam
            ? l10n.journalSwitchExamTitle
            : l10n.journalSwitchLessonTitle,
        message: l10n.journalSwitchScaleDesc(
          gradedCount,
          current.maxGrade.toInt(),
          target.maxGrade.toInt(),
        ),
        confirmLabel: l10n.journalSwitchAndReset,
      );
      if (!confirmed) return;
    }

    ref
        .read(journalDraftProvider(_key).notifier)
        .setLessonType(target, original: day.type, students: day.students);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(journalDraftProvider(_key));
    final type = draft.lessonType ?? day.type;
    final canChangeMentor = can(
      ref.watch(currentRoleProvider),
      AppAction.journalLessonMentor,
    );
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.journalExamSwitch),
            value: type == LessonType.exam,
            onChanged: (exam) => _toggleExam(context, ref, exam: exam),
          ),
          if (canChangeMentor) ...[
            const SizedBox(height: AppSpacing.s2),
            JournalMentorPicker(
              value: draft.mentorId ?? day.mentorId,
              onChanged: (id) => ref
                  .read(journalDraftProvider(_key).notifier)
                  .setMentor(id, original: day.mentorId),
            ),
            if (draft.mentorId != null) ...[
              const SizedBox(height: AppSpacing.s2),
              Text(
                l10n.journalMentorChangedHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
