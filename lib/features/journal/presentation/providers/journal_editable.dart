import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';

/// Whether the person may change a lesson: the server says so for this very lesson (`canEdit`), the
/// lesson has already begun (a future lesson is only shown, as on the web), the role has the
/// journal action, and the center's subscription is not paused. Everything that edits a lesson or a
/// cell asks this one place. Call it from `build`.
bool isLessonEditable(
  WidgetRef ref, {
  required bool canEdit,
  required bool isInFuture,
}) {
  final role = ref.watch(currentRoleProvider);
  final readOnly = ref.watch(isReadOnlyProvider);
  return canEdit &&
      !isInFuture &&
      can(role, AppAction.journalEdit) &&
      !readOnly;
}

/// [isLessonEditable] for the lesson on the day screen.
bool isJournalEditable(WidgetRef ref, JournalDay day) =>
    isLessonEditable(ref, canEdit: day.canEdit, isInFuture: day.isInFuture);

/// Whether the person may cancel the lesson (delete it with its cells). A lesson in the future can be
/// cancelled too. A past one only by Manager and SuperAdmin, and then with a reason.
bool canCancelJournalLesson(WidgetRef ref, JournalDay day) {
  final role = ref.watch(currentRoleProvider);
  final readOnly = ref.watch(isReadOnlyProvider);
  if (readOnly || !day.canEdit || !can(role, AppAction.journalEdit)) {
    return false;
  }
  return !isBeforeDushanbeToday(day.date) ||
      can(role, AppAction.scheduleEditPast);
}

/// Same, for marking the lesson as held by hand (`canSetHeld`, which the server computes with the
/// 7-day window for a mentor). The server refuses a lesson from the future, so it is not offered.
bool canSetJournalHeld(WidgetRef ref, JournalDay day) {
  final role = ref.watch(currentRoleProvider);
  final readOnly = ref.watch(isReadOnlyProvider);
  return day.canSetHeld &&
      !day.isInFuture &&
      can(role, AppAction.journalEdit) &&
      !readOnly;
}

/// Whether the person only reads this journal, whatever the lesson: the role has no journal action
/// (a student). Such a person sees their own row picked out, a classmate's cell does not open, and
/// the staff's bookkeeping ("not held", the offline queue) is not shown. A mentor who cannot change
/// one lesson (a closed month, another mentor's lesson) still sees the mentor's journal.
bool isJournalViewer(WidgetRef ref) =>
    !can(ref.watch(currentRoleProvider), AppAction.journalEdit);
