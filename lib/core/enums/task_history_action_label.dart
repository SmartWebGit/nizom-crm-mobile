import 'package:nizom_crm_mobile/core/enums/task_history_action.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The line a history entry of a task starts with. A status change is worded by the caller, who
/// has the two statuses.
extension TaskHistoryActionLabel on TaskHistoryAction {
  String label(AppLocalizations l10n) => switch (this) {
    TaskHistoryAction.created => l10n.tasksHistoryCreated,
    TaskHistoryAction.updated => l10n.tasksHistoryUpdated,
    TaskHistoryAction.assigned ||
    TaskHistoryAction.reassigned => l10n.tasksHistoryAssigned,
    TaskHistoryAction.cancelled => l10n.tasksHistoryCancelled,
    TaskHistoryAction.commentAdded ||
    TaskHistoryAction.commentUpdated ||
    TaskHistoryAction.commentDeleted => l10n.tasksHistoryComment,
    TaskHistoryAction.attachmentAdded ||
    TaskHistoryAction.attachmentDeleted => l10n.tasksHistoryFile,
    TaskHistoryAction.statusChanged ||
    TaskHistoryAction.deleted ||
    TaskHistoryAction.notificationSent ||
    TaskHistoryAction.other => l10n.tasksHistoryOther,
  };
}
