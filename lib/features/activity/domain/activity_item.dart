import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// One line of the branch's feed (`GetActivityDto`, `nizom-docs/api/activities.md`): a short
/// human record of what happened. [title] and [description] are written by the server in Russian
/// and shown as they are; an unknown [type] is shown by its title too.
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    this.actorName,
    this.byUser = true,
    this.subjectType,
    this.subjectId,
    this.createdAt,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> json) => ActivityItem(
    id: looseInt(json['id']) ?? 0,
    type: trimmedString(json['type']),
    title: trimmedString(json['title']),
    description: nonEmptyString(json['description']),
    actorName: nonEmptyString(json['actorFullName']),
    byUser: json['actorUserId'] != null,
    subjectType: nonEmptyString(json['subjectType']),
    subjectId: looseInt(json['subjectId']),
    createdAt: parseDate(json['createdAt']),
  );

  final int id;
  final String type;
  final String title;
  final String? description;

  /// Who did it; the server writes "Система" when nobody did.
  final String? actorName;

  /// `false`: the system did it (the nightly charge), so the row says "System" in the person's
  /// language and not the server's Russian word.
  final bool byUser;

  /// The main object of the event (`Student`, `Group`, `ClusterGroup`) for a link to its card.
  final String? subjectType;
  final int? subjectId;
  final DateTime? createdAt;
}
