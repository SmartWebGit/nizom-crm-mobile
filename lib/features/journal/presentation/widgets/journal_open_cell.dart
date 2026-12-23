import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_read_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_history.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// "Mon, 10 Nov": which lesson a cell or its sheet is about.
String journalLessonDay(AppLocalizations l10n, JournalLesson lesson) =>
    formatLessonDay(l10n, lesson.date, lesson.weekday) ?? l10n.notSpecified;

/// Opens the sheet of one cell of the month table. An editable one saves by itself, at once, and
/// then a toast says how it went; one that cannot be changed is shown as text.
Future<void> openJournalCell(
  BuildContext context,
  WidgetRef ref, {
  required JournalPeriodKey period,
  required JournalMonthGrid grid,
  required JournalGridStudent student,
  required JournalLesson lesson,
  required JournalCell cell,
  required bool editable,
}) async {
  final l10n = context.l10n;
  final role = ref.read(currentRoleProvider);
  final day = journalLessonDay(l10n, lesson);
  final audit = cell.attendance == null ? null : cell.audit;
  final onHistory = journalCellHistory(
    context,
    role,
    entryId: cell.entryId,
    title: '${student.name} · $day',
  );
  if (!editable) {
    return JournalEntryReadSheet(
      studentName: student.name,
      studentId: student.studentId,
      subtitle: day,
      type: lesson.type,
      attendance: cell.attendance,
      grade: cell.grade,
      bonusPoints: cell.bonusPoints,
      comment: cell.comment,
      category: cell.category,
      audit: audit,
      onHistory: onHistory,
    ).open(context);
  }

  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(journalActionsProvider);
  final windowClosed = isHeldWindowClosed(
    role,
    status: lesson.status,
    canEdit: lesson.canEdit,
    canSetHeld: lesson.canSetHeld,
    isInFuture: lesson.isInFuture,
  );
  // Read before the save: the table loads again with it.
  final isLast = grid.isLastUnmarked(
    lessonId: lesson.id,
    studentId: student.studentId,
  );

  final saved = await JournalEntrySheet.show(
    context,
    studentName: student.name,
    studentId: student.studentId,
    subtitle: day,
    maxGrade: lesson.type.maxGrade,
    attendance: cell.attendance,
    editAttendance: true,
    heldWindowClosed: windowClosed,
    onSave: (result) => actions.saveEntry(
      period,
      JournalEntryUpdate(
        entryId: cell.entryId,
        grade: result.grade,
        bonusPoints: result.bonusPoints,
        attendance: result.attendance,
        comment: result.comment,
        category: result.category,
      ),
    ),
    grade: cell.grade,
    bonusPoints: cell.bonusPoints,
    comment: cell.comment,
    category: cell.category,
    audit: audit,
    onHistory: onHistory,
  );
  if (saved == null) return;
  if (windowClosed && saved.attendance != null) {
    messenger.showWarning(l10n.journalHeldWindowSaved);
    return;
  }
  messenger.showSuccess(
    l10n.journalSaved,
    event: isLast && saved.attendance != null
        ? ToastEvent.lessonDone
        : ToastEvent.saved,
  );
}
