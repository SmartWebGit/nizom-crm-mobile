import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/task_priority_label.dart';
import 'package:nizom_crm_mobile/core/enums/task_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The status, the importance and, for a late task, "Overdue": the badges under a task's title in
/// the list and on its card.
class TaskBadges extends StatelessWidget {
  const TaskBadges({super.key, required this.task});

  final StaffTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: AppSpacing.s1h,
      runSpacing: AppSpacing.s1h,
      children: [
        StatusBadge(label: task.status.label(l10n), tone: task.status.tone),
        StatusBadge(label: task.priority.label(l10n), tone: task.priority.tone),
        if (task.isOverdue)
          StatusBadge(label: l10n.tasksOverdue, tone: StatusTone.error),
      ],
    );
  }
}
