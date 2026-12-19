import 'package:nizom_crm_mobile/core/enums/task_priority.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Text and badge tone of a task's importance.
extension TaskPriorityLabel on TaskPriority {
  String label(AppLocalizations l10n) => switch (this) {
    TaskPriority.low => l10n.tasksPriorityLow,
    TaskPriority.medium => l10n.tasksPriorityMedium,
    TaskPriority.high => l10n.tasksPriorityHigh,
    TaskPriority.critical => l10n.tasksPriorityCritical,
  };

  StatusTone get tone => switch (this) {
    TaskPriority.low => StatusTone.neutral,
    TaskPriority.medium => StatusTone.info,
    TaskPriority.high => StatusTone.warning,
    TaskPriority.critical => StatusTone.error,
  };
}
