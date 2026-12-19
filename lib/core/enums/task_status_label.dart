import 'package:nizom_crm_mobile/core/enums/task_status.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Text and badge tone of a task's status, in one place for every task screen.
extension TaskStatusLabel on TaskStatus {
  String label(AppLocalizations l10n) => switch (this) {
    TaskStatus.newTask => l10n.tasksStatusNew,
    TaskStatus.inProgress => l10n.tasksStatusInProgress,
    TaskStatus.submitted => l10n.tasksStatusSubmitted,
    TaskStatus.returned => l10n.tasksStatusReturned,
    TaskStatus.completed => l10n.tasksStatusCompleted,
    TaskStatus.cancelled => l10n.tasksStatusCancelled,
  };

  StatusTone get tone => switch (this) {
    TaskStatus.newTask || TaskStatus.cancelled => StatusTone.neutral,
    TaskStatus.inProgress => StatusTone.info,
    TaskStatus.submitted => StatusTone.warning,
    TaskStatus.returned => StatusTone.error,
    TaskStatus.completed => StatusTone.success,
  };
}
