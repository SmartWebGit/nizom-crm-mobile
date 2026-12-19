import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/task_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_facts_card.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';

/// Who, by when and about what: the facts of a task's card, one line each with its icon.
class TaskFactsCard extends StatelessWidget {
  const TaskFactsCard({super.key, required this.task});

  final StaffTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final due = task.dueDate;
    return PersonFactsCard(
      facts: [
        (
          icon: LucideIcons.user,
          label: l10n.tasksAssignedTo,
          value: task.assigneeName,
        ),
        (
          icon: LucideIcons.userCheck,
          label: l10n.tasksAssignedBy,
          value: task.assignedByName,
        ),
        (
          icon: LucideIcons.calendarClock,
          label: l10n.tasksDue,
          value: due == null ? null : formatDateTime(due),
        ),
        (
          icon: LucideIcons.tag,
          label: l10n.tasksFieldCategory,
          value: task.category.label(l10n),
        ),
      ],
    );
  }
}
