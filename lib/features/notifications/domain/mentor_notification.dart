import 'package:nizom_crm_mobile/core/utils/date.dart';

/// Why the mentor got a notification (`mentor-notifications.md`, "Значения `type`"). Unknown types
/// draw as a plain notice, never as a raw string.
enum MentorNotificationType {
  transferredIn('StudentTransferredIn'),
  transferredOut('StudentTransferredOut'),
  betweenOwnGroups('StudentTransferredBetweenOwnGroups'),
  other('');

  const MentorNotificationType(this.key);

  final String key;

  static MentorNotificationType parse(Object? value) {
    for (final type in values) {
      if (type.key.isNotEmpty && type.key == value) return type;
    }
    return other;
  }
}

/// One notification of `GET /api/MyNotifications`. The ids stay in the model for actions (mark
/// read, open the group) and are never shown.
class MentorNotification {
  const MentorNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    this.centerName,
    this.targetGroupId,
    this.createdAt,
  });

  factory MentorNotification.fromJson(Map<String, dynamic> json) {
    return MentorNotification(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: MentorNotificationType.parse(json['type']),
      title: (json['title'] as String?)?.trim() ?? '',
      message: (json['message'] as String?)?.trim() ?? '',
      isRead: json['isRead'] == true,
      centerName: (json['centerName'] as String?)?.trim(),
      targetGroupId: (json['targetGroupId'] as num?)?.toInt(),
      createdAt: parseDate(json['createdAt']),
    );
  }

  final int id;
  final MentorNotificationType type;
  final String title;
  final String message;
  final bool isRead;
  final String? centerName;
  final int? targetGroupId;

  /// Dushanbe wall clock.
  final DateTime? createdAt;

  /// Only "came in" and "moved between your groups" lead somewhere: the target group.
  int? get groupToOpen => switch (type) {
    MentorNotificationType.transferredIn ||
    MentorNotificationType.betweenOwnGroups => targetGroupId,
    _ => null,
  };

  MentorNotification read() => MentorNotification(
    id: id,
    type: type,
    title: title,
    message: message,
    isRead: true,
    centerName: centerName,
    targetGroupId: targetGroupId,
    createdAt: createdAt,
  );
}
