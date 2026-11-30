import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'mentor_notification.freezed.dart';
part 'mentor_notification.g.dart';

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
@Freezed(toJson: false)
abstract class MentorNotification with _$MentorNotification {
  const factory MentorNotification({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(fromJson: MentorNotificationType.parse)
    required MentorNotificationType type,
    @JsonKey(fromJson: trimmedString) required String title,
    @JsonKey(fromJson: trimmedString) required String message,
    @JsonKey(defaultValue: false) required bool isRead,
    @JsonKey(fromJson: nonEmptyString) String? centerName,
    int? targetGroupId,

    /// Dushanbe wall clock.
    @JsonKey(fromJson: parseDate) DateTime? createdAt,
  }) = _MentorNotification;

  const MentorNotification._();

  factory MentorNotification.fromJson(Map<String, dynamic> json) =>
      _$MentorNotificationFromJson(json);

  /// Only "came in" and "moved between your groups" lead somewhere: the target group.
  int? get groupToOpen => switch (type) {
    MentorNotificationType.transferredIn ||
    MentorNotificationType.betweenOwnGroups => targetGroupId,
    _ => null,
  };

  MentorNotification read() => copyWith(isRead: true);
}
