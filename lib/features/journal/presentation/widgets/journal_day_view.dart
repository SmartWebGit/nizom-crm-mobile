import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_read_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_future_card.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_window_note.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_history.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_plan_note.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_student_row.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_student_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_summary.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_topic_tile.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_empty_card.dart';

/// One lesson of the journal (DESIGN.md, "Журнал · день"): the topic and homework row (it opens the
/// lesson sheet), the summary card, and a row per student. What the mentor changes goes to the
/// draft (`journalDraftProvider`), not to the server: the pinned save bar sends it.
///
/// The rows are a plain column, not a list: a group has dozens of students and the whole screen
/// scrolls as one (no scroll inside a scroll).
class JournalDayView extends ConsumerWidget {
  const JournalDayView({super.key, required this.groupId, required this.day});

  final int groupId;
  final JournalDay day;

  /// All changes of the student's cell, for those who may read them.
  VoidCallback? _historyOf(
    BuildContext context,
    Role? role,
    JournalStudentEntry student,
  ) => journalCellHistory(
    context,
    role,
    entryId: student.entryId,
    title: [
      student.studentName,
      ?formatLessonDay(context.l10n, day.date, day.weekday),
    ].join(' · '),
  );

  /// The student sheet: status, grade, bonus and comment, written to the draft as they change.
  Future<void> _editEntry(
    BuildContext context,
    Role? role,
    JournalStudentEntry student,
  ) {
    final entryId = student.entryId;
    if (entryId == null) return Future.value();
    return JournalStudentSheet.show(
      context,
      groupId: groupId,
      day: day,
      entryId: entryId,
      historyOf: (student) => _historyOf(context, role, student),
    );
  }

  /// The cell as text, for someone who cannot change it.
  Future<void> _viewEntry(
    BuildContext context,
    Role? role,
    JournalStudentEntry student,
  ) {
    return JournalEntryReadSheet(
      studentName: student.studentName,
      studentId: student.studentId,
      type: day.type,
      attendance: student.attendance,
      grade: student.grade,
      bonusPoints: student.bonusPoints,
      comment: student.comment,
      category: student.category,
      audit: student.attendance == null ? null : student.audit,
      onHistory: _historyOf(context, role, student),
    ).open(context);
  }

  /// What a tap on the name or the grade does. An editable cell opens the student sheet (the
  /// status is there too). A cell that cannot be changed opens only when there is a comment to
  /// read. A student reads only their own: the mentor's word about a classmate is not theirs.
  VoidCallback? _studentTap(
    BuildContext context,
    Role? role, {
    required bool editable,
    required JournalStudentEntry student,
    required bool private,
  }) {
    if (!student.hasEntry || private) return null;
    if (!editable) {
      return student.comment == null
          ? null
          : () => _viewEntry(context, role, student);
    }
    return () => _editEntry(context, role, student);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (groupId: groupId, lessonId: day.lessonId);
    final draft = ref.watch(journalDraftProvider(key));
    final notifier = ref.read(journalDraftProvider(key).notifier);
    final editable = isJournalEditable(ref, day);
    final role = ref.watch(currentRoleProvider);
    final mode = ref.watch(journalRowModeProvider(groupId));
    final viewer = isJournalViewer(ref);
    final selfId = viewer ? ref.watch(selfStudentIdProvider) : null;

    final type = draft.lessonType ?? day.type;
    final names = formatShortNamesDistinct([
      for (final student in day.students) student.studentName,
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (day.isInFuture) ...[
          JournalFutureCard(viewer: viewer),
          const SizedBox(height: AppSpacing.s2),
        ],
        JournalLessonPlanNote(groupId: groupId),
        JournalTopicTile(groupId: groupId, day: day),
        const SizedBox(height: AppSpacing.s2),
        if (editable && isDayHeldWindowClosed(role, day)) ...[
          const JournalHeldWindowNote(),
          const SizedBox(height: AppSpacing.s2),
        ],
        JournalSummary(groupId: groupId, day: day),
        const SizedBox(height: AppSpacing.s3),
        if (day.students.isEmpty)
          BlockEmptyCard(
            message: context.l10n.journalNoStudents,
            icon: LucideIcons.users,
          )
        else ...[
          for (final (index, student) in day.students.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s1h),
            JournalStudentRow(
              key: ValueKey(student.studentId),
              student: student,
              attendance: draft.attendanceOf(student),
              grade: draft.gradeOf(student),
              bonus: draft.bonusOf(student),
              onAttendanceChanged: editable && student.hasEntry
                  ? (status) => notifier.setAttendance(student, status)
                  : null,
              hasComment:
                  draft.commentOf(student) != null &&
                  !_private(viewer, selfId, student),
              mode: mode,
              maxGrade: type.maxGrade.toInt(),
              future: day.isInFuture,
              onGradeChanged: editable && student.entryId != null
                  ? (grade) =>
                        notifier.setEntryDetails(student.entryId!, grade: grade)
                  : null,
              onGradeTap: _studentTap(
                context,
                role,
                editable: editable,
                student: student,
                private: _private(viewer, selfId, student),
              ),
              viewer: viewer,
              own: viewer && selfId != null && student.studentId == selfId,
              name: names[index],
            ),
          ],
        ],
      ],
    );
  }

  /// A classmate's cell for a student: the mark is seen, the comment is not.
  static bool _private(bool viewer, int? selfId, JournalStudentEntry student) =>
      viewer && student.studentId != selfId;
}
