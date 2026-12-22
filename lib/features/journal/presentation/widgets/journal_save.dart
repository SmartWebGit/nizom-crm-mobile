import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// Sends the unsaved changes of one lesson and says how it went: "Saved", "Saved later" (no
/// connection, the changes wait in the phone's queue) or the reason of a refusal. A new teacher who
/// teaches another group at that time is asked about first. Used by the pinned save bar and by the
/// "Save" of the lesson sheet, so both behave the same.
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
  // Read before the save: it takes the marks out of the draft.
  final lessonDone = _marksTheLast(
    ref.read(journalDayProvider(key)).value,
    ref.read(journalDraftProvider(key)),
  );

  try {
    // If the user says no to the teacher clash, `saved` is null and nothing is shown.
    final saved = await sendWithMentorConflictCheck<bool>(
      context,
      ({required bool confirmMentorConflict}) => ref
          .read(journalDraftProvider(key).notifier)
          .save(confirmMentorConflict: confirmMentorConflict),
    );
    if (saved != true) return false;
    // Queued (no connection) is not "saved" yet: say so, and that it will be.
    if (ref.read(journalDraftProvider(key)).queued) {
      messenger.showWarning(l10n.journalSavedLater);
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

/// Whether [draft] marks the last of the students, so that this save finishes the lesson. A later
/// save of a grade or the topic is an ordinary one.
bool _marksTheLast(JournalDay? day, JournalDraft draft) {
  if (day == null) return false;
  final students = day.students.where((student) => student.hasEntry);
  return students.any((student) => student.attendance == null) &&
      students.every((student) => draft.attendanceOf(student) != null);
}
