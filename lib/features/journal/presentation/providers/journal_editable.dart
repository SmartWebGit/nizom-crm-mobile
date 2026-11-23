import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';

/// Whether the person may change this lesson: the server says so for this very lesson
/// (`canEdit`), the lesson has already begun (a future lesson is only shown, as on the web), the
/// role has the journal action, and the center's subscription is not paused.
/// Everything that edits the lesson asks this one place. Call it from `build`.
bool isJournalEditable(WidgetRef ref, JournalDay day) {
  final role = ref.watch(currentRoleProvider);
  final readOnly = ref.watch(isReadOnlyProvider);
  return day.canEdit &&
      !day.isInFuture &&
      can(role, AppAction.journalEdit) &&
      !readOnly;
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
