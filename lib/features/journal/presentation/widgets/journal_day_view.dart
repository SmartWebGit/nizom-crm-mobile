import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';

import 'journal_columns_header.dart';
import 'journal_entry_sheet.dart';
import 'journal_lesson_actions.dart';
import 'journal_lesson_settings.dart';
import 'journal_student_row.dart';
import 'journal_summary.dart';
import 'journal_topic_card.dart';

/// One lesson of the journal: topic and homework, the attendance summary, and a row per student.
/// What the mentor changes goes to the draft (`journalDraftProvider`), not to the server: the
/// pinned save bar sends it.
///
/// The rows are a plain column, not a list: a group has dozens of students and the whole screen
/// scrolls as one (no scroll inside a scroll).
class JournalDayView extends ConsumerWidget {
  const JournalDayView({super.key, required this.groupId, required this.day});

  final int groupId;
  final JournalDay day;

  Future<void> _editEntry(
    BuildContext context,
    JournalStudentEntry student,
    JournalDraft draft,
    JournalDraftNotifier notifier,
  ) async {
    final entryId = student.entryId;
    if (entryId == null) return;

    final result = await JournalEntrySheet.show(
      context,
      studentName: student.studentName,
      maxGrade: day.type.maxGrade,
      attendance: draft.attendanceOf(student),
      grade: draft.gradeOf(student),
      bonusPoints: draft.bonusOf(student),
      comment: draft.commentOf(student),
      category: draft.categoryOf(student),
      audit: student.attendance == null ? null : student.audit,
    );
    if (result == null) return;

    notifier.setEntryDetails(
      entryId,
      grade: result.grade,
      bonusPoints: result.bonusPoints,
      comment: result.comment,
      category: result.category,
    );
  }

  /// The cell as text, for someone who cannot change it.
  Future<void> _viewEntry(BuildContext context, JournalStudentEntry student) {
    return JournalEntrySheet.show(
      context,
      studentName: student.studentName,
      maxGrade: day.type.maxGrade,
      attendance: student.attendance,
      readOnly: true,
      grade: student.grade,
      bonusPoints: student.bonusPoints,
      comment: student.comment,
      category: student.category,
      audit: student.attendance == null ? null : student.audit,
    );
  }

  /// What a tap on the grade tile does. Like on the web, the editable cell opens once the student
  /// is marked (an absent one can still get a comment). A cell that cannot be changed opens only
  /// when there is a comment to read.
  VoidCallback? _gradeTap(
    BuildContext context, {
    required bool editable,
    required JournalStudentEntry student,
    required JournalDraft draft,
    required JournalDraftNotifier notifier,
  }) {
    if (!student.hasEntry) return null;
    if (!editable) {
      return student.comment == null
          ? null
          : () => _viewEntry(context, student);
    }
    if (draft.attendanceOf(student) == null) return null;
    return () => _editEntry(context, student, draft, notifier);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (groupId: groupId, lessonId: day.lessonId);
    final draft = ref.watch(journalDraftProvider(key));
    final notifier = ref.read(journalDraftProvider(key).notifier);
    final editable = isJournalEditable(ref, day);

    // A student without a cell cannot be marked, so he is not counted either.
    final counts = JournalCounts.of(
      day.students.where((s) => s.hasEntry).map(draft.attendanceOf),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JournalTopicCard(
          day: day,
          topic: draft.topic ?? day.topic,
          homework: draft.homework ?? day.homework,
          editable: editable,
          onTopicChanged: notifier.setTopic,
          onHomeworkChanged: notifier.setHomework,
        ),
        const SizedBox(height: AppSpacing.s3),
        if (editable) ...[
          JournalLessonSettings(groupId: groupId, day: day),
          const SizedBox(height: AppSpacing.s3),
        ],
        JournalSummary(counts: counts),
        const SizedBox(height: AppSpacing.s3),
        JournalLessonActions(groupId: groupId, day: day),
        if (day.isInFuture) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            context.l10n.journalFutureLesson,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s3),
        if (day.students.isEmpty)
          BlockEmptyCard(
            message: context.l10n.journalNoStudents,
            icon: Icons.groups_outlined,
          )
        else ...[
          const JournalColumnsHeader(),
          const SizedBox(height: AppSpacing.s1),
          for (final student in day.students) ...[
            const Divider(height: 1),
            JournalStudentRow(
              key: ValueKey(student.studentId),
              student: student,
              attendance: draft.attendanceOf(student),
              grade: draft.gradeOf(student),
              bonus: draft.bonusOf(student),
              onAttendanceTap: editable && student.hasEntry
                  ? () => notifier.cycleAttendance(student)
                  : null,
              hasComment: draft.commentOf(student) != null,
              onGradeTap: _gradeTap(
                context,
                editable: editable,
                student: student,
                draft: draft,
                notifier: notifier,
              ),
            ),
          ],
        ],
      ],
    );
  }
}
