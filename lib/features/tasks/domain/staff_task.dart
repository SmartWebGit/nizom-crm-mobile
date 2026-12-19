import 'package:nizom_crm_mobile/core/enums/task_category.dart';
import 'package:nizom_crm_mobile/core/enums/task_priority.dart';
import 'package:nizom_crm_mobile/core/enums/task_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A task of the branch's staff (`GetTaskDto`, `nizom-docs/api/tasks.md`). [dueDate] is the
/// Dushanbe wall-clock moment, ready to show.
class StaffTask {
  const StaffTask({
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
    required this.category,
    required this.approvalRequired,
    required this.isOverdue,
    this.description,
    this.expectedResult,
    this.dueDate,
    this.assigneeId,
    this.assigneeName,
    this.assignedByName,
    this.cancelReason,
    this.commentsCount = 0,
  });

  factory StaffTask.fromJson(Map<String, dynamic> json) => StaffTask(
    id: looseInt(json['id']) ?? 0,
    title: trimmedString(json['title']),
    status: TaskStatus.fromValue(looseInt(json['status'])),
    priority: TaskPriority.fromValue(looseInt(json['priority'])),
    category: TaskCategory.fromValue(looseInt(json['category'])),
    approvalRequired: json['approvalRequired'] != false,
    isOverdue: json['isOverdue'] == true,
    description: nonEmptyString(json['description']),
    expectedResult: nonEmptyString(json['expectedResult']),
    dueDate: parseDate(json['dueDate']),
    assigneeId: looseInt(json['assignedToUserId']),
    assigneeName: nonEmptyString(json['assignedToFullName']),
    assignedByName: nonEmptyString(json['assignedByFullName']),
    cancelReason: nonEmptyString(json['cancelReason']),
    commentsCount: looseInt(json['commentsCount']) ?? 0,
  );

  final int id;
  final String title;
  final TaskStatus status;
  final TaskPriority priority;
  final TaskCategory category;

  /// `false`: submitting closes the task at once, nobody checks it.
  final bool approvalRequired;

  /// The deadline has passed and the task is not closed (the server counts it).
  final bool isOverdue;
  final String? description;
  final String? expectedResult;
  final DateTime? dueDate;

  /// The account (`User.Id`) the task is given to.
  final int? assigneeId;
  final String? assigneeName;
  final String? assignedByName;
  final String? cancelReason;
  final int commentsCount;
}
