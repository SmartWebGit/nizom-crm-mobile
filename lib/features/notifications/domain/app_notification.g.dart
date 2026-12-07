// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_notification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) =>
    _AppNotification(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: trimmedString(json['type']),
      category: NotificationCategory.parse(json['category']),
      isHigh: _isHigh(json['priority']),
      title: trimmedString(json['title']),
      body: trimmedString(json['body']),
      link: NotificationLink.fromJson(json['data']),
      isRead: json['isRead'] as bool? ?? false,
      centerName: nonEmptyString(json['centerName']),
      createdAt: parseDate(json['createdAt']),
    );
