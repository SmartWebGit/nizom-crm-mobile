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
  joinDate: parseDate(json['joinDate']),
  billingFromDate: parseDate(json['billingFromDate']),
  paymentStatus: PaymentStatus.fromValue(json['paymentStatus']),
  paymentState: PaymentState.fromValue(json['paymentState']),
  averageScore: json['averageScore'] as num? ?? 0,
  attendanceRatePercent: json['attendanceRatePercent'] as num? ?? 0,
  presentCount: (json['presentCount'] as num?)?.toInt() ?? 0,
  lateCount: (json['lateCount'] as num?)?.toInt() ?? 0,
  absentCount: (json['absentCount'] as num?)?.toInt() ?? 0,
  isCluster: json['isCluster'] as bool? ?? false,
  clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
  clusterGroupName: nonEmptyString(json['clusterGroupName']),
  groupImageUrl: fileUrl(json['groupImagePath']),
  courseImageUrl: fileUrl(json['courseImagePath']),
  upcomingDueDate: parseDate(json['upcomingDueDate']),
  upcomingAmount: json['upcomingAmount'] as num?,
);
