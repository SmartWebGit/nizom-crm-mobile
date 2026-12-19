import 'package:nizom_crm_mobile/core/enums/task_history_action.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// One line of a task's history (`TaskHistoryDto`). [oldValue] and [newValue] of a status change
/// are the statuses' names (`"Submitted"`), not numbers.
class TaskHistoryItem {
  const TaskHistoryItem({
    required this.id,
    required this.action,
    this.oldValue,
    this.newValue,
    this.comment,
    this.authorName,
    this.createdAt,
  });

  factory TaskHistoryItem.fromJson(Map<String, dynamic> json) =>
      TaskHistoryItem(
        id: looseInt(json['id']) ?? 0,
        action: TaskHistoryAction.fromValue(looseInt(json['actionType'])),
        oldValue: nonEmptyString(json['oldValue']),
        newValue: nonEmptyString(json['newValue']),
        comment: nonEmptyString(json['comment']),
        authorName: nonEmptyString(json['performedByFullName']),
        createdAt: parseDate(json['createdAt']),
      );

  final TaskHistoryAction action;
  final int id;
  final String? oldValue;
  final String? newValue;
  final String? comment;
  final String? authorName;
  final DateTime? createdAt;
}
