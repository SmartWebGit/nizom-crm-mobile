import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';

import 'journal_audit_line.dart';
import 'journal_student_fields.dart';

/// The sheet "Student at the lesson" (DESIGN.md): `‹ Name ›` to step through the students,
/// "7 of 10 · 25 Nov", the four big attendance keys with labels, the grade (keys 0–10, or a field
/// 0–100 at an exam), bonus points with a stepper, the comment with its category. At the bottom
/// "Back to journal" and "Next student".
///
/// Everything goes to the lesson's draft at once, like the keys of the rows: the changes add up
/// and are sent together by "Save" on the journal. Only students with a cell are stepped through.
class JournalStudentSheet extends ConsumerStatefulWidget {
  const JournalStudentSheet({
    super.key,
    required this.groupId,
    required this.day,
    required this.entryId,
  });

  final int groupId;
  final JournalDay day;

  /// The cell the sheet opens on.
  final int entryId;

  static Future<void> show(
    BuildContext context, {
    required int groupId,
    required JournalDay day,
    required int entryId,
  }) {
    return showAppSheet<void>(
      context,
      builder: (_) =>
          JournalStudentSheet(groupId: groupId, day: day, entryId: entryId),
    );
  }

  @override
  ConsumerState<JournalStudentSheet> createState() =>
      _JournalStudentSheetState();
}

class _JournalStudentSheetState extends ConsumerState<JournalStudentSheet> {
  late final List<JournalStudentEntry> _students = [
    for (final student in widget.day.students)
      if (student.hasEntry) student,
  ];
  late int _index = _students
      .indexWhere((student) => student.entryId == widget.entryId)
      .clamp(0, _students.length - 1);

  JournalLessonKey get _key =>
      (groupId: widget.groupId, lessonId: widget.day.lessonId);

  void _step(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= _students.length) return;
    FocusScope.of(context).unfocus();
    setState(() => _index = next);
  }

  /// A status for this student. "Absent" takes the grade and the bonus away, as on the web.
  void _pickStatus(JournalStudentEntry student, AttendanceStatus status) {
    final notifier = ref.read(journalDraftProvider(_key).notifier);
    final draft = ref.read(journalDraftProvider(_key));
    notifier.setAttendance(student, status);
    if (status != AttendanceStatus.absent) return;
    final entryId = student.entryId;
    if (entryId == null) return;
    final hadGrade = (draft.gradeOf(student) ?? 0) > 0;
    final hadBonus = (draft.bonusOf(student) ?? 0) > 0;
    if (hadGrade || hadBonus) {
      notifier.setEntryDetails(
        entryId,
        grade: hadGrade ? 0 : null,
        bonusPoints: hadBonus ? 0 : null,
      );
    }
  }

  String _subtitle() {
    final l10n = context.l10n;
    final date = widget.day.date;
    return [
      l10n.journalStudentPosition(_index + 1, _students.length),
      if (date != null) formatDayMonthShort(l10n, date),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    if (_students.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final draft = ref.watch(journalDraftProvider(_key));
    final student = _students[_index];
    final isLast = _index == _students.length - 1;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
              child: Row(
                children: [
                  AppIconButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip: l10n.journalPrevStudent,
                    onPressed: _index > 0 ? () => _step(-1) : null,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            student.studentName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          _subtitle(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppIconButton(
                    icon: Icons.chevron_right_rounded,
                    tooltip: l10n.journalNextStudent,
                    onPressed: isLast ? null : () => _step(1),
                  ),
                ],
              ),
            ),
            Center(
              child: JournalAuditLine(
                audit: student.attendance == null ? null : student.audit,
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StatusKeyRow(
                      labeled: true,
                      value: draft.attendanceOf(student),
                      onChanged: (status) => _pickStatus(student, status),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    JournalStudentFields(
                      // Another student starts with his own comment and grade text.
                      key: ValueKey(student.entryId),
                      groupId: widget.groupId,
                      day: widget.day,
                      student: student,
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    Text(
                      l10n.journalChangesNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                0,
                AppSpacing.s4,
                AppSpacing.s4,
              ),
              child: Row(
                children: [
                  // `flex` keeps "Next student" in full on a narrow phone.
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: l10n.journalBackToJournal,
                      variant: AppButtonVariant.outline,
                      size: AppButtonSize.medium,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    // The longer words need the wider half.
                    flex: 3,
                    child: AppButton(
                      label: isLast
                          ? l10n.journalEntryDone
                          : l10n.journalNextStudent,
                      size: AppButtonSize.medium,
                      onPressed: isLast
                          ? () => Navigator.of(context).pop()
                          : () => _step(1),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
