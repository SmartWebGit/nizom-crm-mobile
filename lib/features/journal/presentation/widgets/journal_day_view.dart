import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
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
      gradeEnabled: draft.attendanceOf(student) != AttendanceStatus.absent,
      grade: draft.gradeOf(student),
      bonusPoints: draft.bonusOf(student),
      comment: draft.commentOf(student),
      category: draft.categoryOf(student),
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
          key: ValueKey(day.lessonId),
          day: day,
          editable: editable,
          onTopicChanged: notifier.setTopic,
          onHomeworkChanged: notifier.setHomework,
        ),
        const SizedBox(height: AppSpacing.s3),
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
              // Like on the web: the cell opens once the student is marked (an absent one can
              // still get a comment), and not before.
              onGradeTap:
                  editable &&
                      student.hasEntry &&
                      draft.attendanceOf(student) != null
                  ? () => _editEntry(context, student, draft, notifier)
                  : null,
            ),
          ],
        ],
      ],
    );
  }
}
