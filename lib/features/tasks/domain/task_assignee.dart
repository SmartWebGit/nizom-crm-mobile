import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// Someone a task can be given to (`GET /api/tasks/assignable-users`).
class TaskAssignee {
  const TaskAssignee({required this.id, required this.fullName});

  factory TaskAssignee.fromJson(Map<String, dynamic> json) => TaskAssignee(
    id: looseInt(json['id']) ?? 0,
    fullName: trimmedString(json['fullName']),
  );

  final int id;
  final String fullName;
}
