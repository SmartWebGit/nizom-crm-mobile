import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/mentor_conflict.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/journal/domain/grade_reset.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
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
        if (!context.mounted) {
          messenger.showError(_leftMessage(l10n, error));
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

/// The lesson was left before the answer came: nobody can be asked any more, but what was typed
/// waits in the lesson.
String _leftMessage(AppLocalizations l10n, ApiException error) => [
  if (!error.asksGradeReset && !error.isTimeConflict) errorMessage(l10n, error),
  l10n.journalKeptUnsaved,
].join('\n');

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
