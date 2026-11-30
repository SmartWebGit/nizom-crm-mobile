// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mentor_notification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MentorNotification _$MentorNotificationFromJson(Map<String, dynamic> json) =>
    _MentorNotification(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: MentorNotificationType.parse(json['type']),
      title: trimmedString(json['title']),
      message: trimmedString(json['message']),
      isRead: json['isRead'] as bool? ?? false,
      centerName: nonEmptyString(json['centerName']),
      targetGroupId: (json['targetGroupId'] as num?)?.toInt(),
      createdAt: parseDate(json['createdAt']),
    );
