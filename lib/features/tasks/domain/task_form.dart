import 'package:nizom_crm_mobile/core/enums/task_category.dart';
import 'package:nizom_crm_mobile/core/enums/task_priority.dart';

/// What the form of a task collects. [dueDate] is the Dushanbe wall-clock moment; the repository
/// turns it into the server's instant. [assigneeId] is used only for a new task: a later change of
/// the assignee is its own request.
class TaskForm {
  const TaskForm({
    required this.title,
    required this.category,
    required this.priority,
    required this.dueDate,
    required this.approvalRequired,
    this.description = '',
    this.expectedResult = '',
    this.assigneeId,
  });

  final String title;
  final String description;
  final String expectedResult;
  final TaskCategory category;
  final TaskPriority priority;
  final DateTime dueDate;
  final bool approvalRequired;
  final int? assigneeId;
}
