// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_group_overview_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentGroupOverviewItem _$StudentGroupOverviewItemFromJson(
  Map<String, dynamic> json,
) => _StudentGroupOverviewItem(
  groupId: (json['groupId'] as num?)?.toInt() ?? 0,
  groupName: json['groupName'] as String? ?? '',
  courseName: json['courseName'] as String? ?? '',
  isActiveMembership: json['isActiveMembership'] as bool? ?? true,
  leaveDate: parseDate(_readLeaveDate(json, 'leaveDate')),
  paymentStatus: PaymentStatus.fromValue(json['paymentStatus']),
  averageScore: json['averageScore'] as num? ?? 0,
  attendanceRatePercent: json['attendanceRatePercent'] as num? ?? 0,
  isCluster: json['isCluster'] as bool? ?? false,
  clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
  clusterGroupName: nonEmptyString(json['clusterGroupName']),
  upcomingDueDate: parseDate(json['upcomingDueDate']),
  upcomingAmount: json['upcomingAmount'] as num?,
);
