import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A comment under a task (`TaskCommentDto`). A system comment is written by the server itself
/// and cannot be changed.
class TaskComment {
  const TaskComment({
    required this.id,
    required this.text,
    required this.isSystem,
    this.authorName,
    this.createdAt,
  });

  factory TaskComment.fromJson(Map<String, dynamic> json) => TaskComment(
    id: looseInt(json['id']) ?? 0,
    text: trimmedString(json['comment']),
    isSystem: json['isSystem'] == true,
    authorName: nonEmptyString(json['userFullName']),
    createdAt: parseDate(json['createdAt']),
  );

  final int id;
  final String text;
  final bool isSystem;
  final String? authorName;
  final DateTime? createdAt;
}
