import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_badges.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One task of the list: the title, the assignee and the deadline under it, the badges below. A
/// tap opens the card.
class TaskRow extends StatelessWidget {
  const TaskRow({super.key, required this.task, this.skeleton = false});

  final StaffTask task;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final due = task.dueDate;
    final subtitle = [
      ?task.assigneeName,
      if (due != null) formatDateTime(due),
    ].join(' · ');
    return AppTile(
      title: task.title,
      titleMaxLines: 2,
      subtitle: subtitle.isEmpty ? null : subtitle,
      bottom: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TaskBadges(task: task),
      ),
      onTap: skeleton || task.id <= 0
          ? null
          : () => context.push(AppRoutes.task(task.id)),
    );
  }
}
