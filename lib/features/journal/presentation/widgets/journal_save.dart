import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/mentor_conflict.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/grade_reset.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// Sends the unsaved changes of one lesson and says how it went: "Saved", "Saved later" (no
/// connection, the changes wait in the phone's queue), "saved, but the lesson is not held" (a mentor
/// after the 7-day window) or the reason of a refusal. A new teacher who teaches another group at
/// that time and grades that would be reset are asked about first. Used by the pinned save bar and
/// by the "Save" of the lesson sheet, so both behave the same.
///
/// Returns `true` when the changes were sent or queued.
Future<bool> saveJournalDraft(
  BuildContext context,
  WidgetRef ref,
  JournalLessonKey key,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  FocusScope.of(context).unfocus();
  final notifier = ref.read(journalDraftProvider(key).notifier);
  // Read before the save: it takes the marks out of the draft.
  final day = ref.read(journalDayProvider(key)).value;
  final draft = ref.read(journalDraftProvider(key));
  final lessonDone = _marksTheLast(day, draft);
  final notHeld =
      day != null &&
      isDayHeldWindowClosed(ref.read(currentRoleProvider), day) &&
      draft.entries.values.any((edit) => edit.attendance != null);

  // Both questions may come up in one save: what was agreed to is not asked again.
  var resetAgreed = false;
  Future<bool> send({required bool confirmMentorConflict}) async {
    while (true) {
      try {
        return await notifier.save(
          confirmMentorConflict: confirmMentorConflict,
          confirmGradeReset: resetAgreed,
        );
      } on ApiException catch (error) {
        if (!context.mounted || !_isOnScreen(context, ref, key)) {
          messenger.showError(_leftMessage(l10n, error, day));
          return false;
        }
        if (!error.asksGradeReset || resetAgreed) rethrow;
        if (!await _askGradeReset(context)) return false;
        resetAgreed = true;
      }
    }
  }

  try {
    // If the user says no to a question, `saved` is not true and nothing is shown.
    final saved = await sendWithMentorConflictCheck<bool>(context, send);
    if (saved != true) return false;
    // Queued (no connection) is not "saved" yet: say so, and that it will be.
    if (notifier.isQueued) {
      messenger.showWarning(l10n.journalSavedLater);
    } else if (notHeld) {
      messenger.showWarning(l10n.journalHeldWindowSaved);
    } else {
      messenger.showSuccess(
        l10n.journalSaved,
        event: lessonDone ? ToastEvent.lessonDone : ToastEvent.saved,
      );
    }
    return true;
  } on Object catch (error) {
    messenger.showError(errorMessage(l10n, error));
    return false;
  }
}

/// Whether the person still looks at the lesson: not at another one, another section of the app or a
/// screen above it.
bool _isOnScreen(BuildContext context, WidgetRef ref, JournalLessonKey key) =>
    TickerMode.getValuesNotifier(context).value.enabled &&
    ref.read(journalActiveLessonProvider(key.groupId)).value?.id ==
        key.lessonId;

/// The lesson was left before the server refused. A question about it would be taken for what is on
/// screen now, so it is not asked: what was typed waits in the lesson, and the toast names it.
String _leftMessage(
  AppLocalizations l10n,
  ApiException error,
  JournalDay? day,
) {
  final reason = errorMessage(l10n, error);
  // Signed out: there is no lesson to go back to.
  if (day == null || error.kind == ApiErrorKind.unauthorized) return reason;
  final lesson = [
    if (day.groupName.isNotEmpty) day.groupName,
    ?formatLessonDay(l10n, day.date, day.weekday),
  ].join(' · ');
  return [
    if (!error.asksGradeReset && !error.isTimeConflict) reason,
    l10n.journalKeptUnsaved(lesson),
  ].join('\n');
}

/// The lesson stops being an exam while it has grades: they are reset, and the server saves nothing
/// until the person agrees.
Future<bool> _askGradeReset(BuildContext context) => showConfirmDialog(
  context,
  title: context.l10n.journalSwitchLessonTitle,
  message: context.l10n.journalGradesResetDesc,
  confirmLabel: context.l10n.journalSwitchAndReset,
  tone: AppTone.warning,
);

/// Whether [draft] marks the last of the students, so that this save finishes the lesson. A later
/// save of a grade or the topic is an ordinary one.
bool _marksTheLast(JournalDay? day, JournalDraft draft) {
  if (day == null) return false;
  final students = day.students.where((student) => student.hasEntry);
  return students.any((student) => student.attendance == null) &&
      students.every((student) => draft.attendanceOf(student) != null);
}
