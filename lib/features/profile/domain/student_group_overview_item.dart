import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'student_group_overview_item.freezed.dart';
part 'student_group_overview_item.g.dart';

/// A group of the student, current or past, with their progress in it
/// (`GET /api/Student/{id}/groups-overview`).
@Freezed(toJson: false)
abstract class StudentGroupOverviewItem with _$StudentGroupOverviewItem {
  const factory StudentGroupOverviewItem({
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(defaultValue: '') required String courseName,
    @Default(true) bool isActiveMembership,

    /// `leaveDate`, or `leftDate` in some responses.
    @JsonKey(readValue: _readLeaveDate, fromJson: parseDate)
    DateTime? leaveDate,
    @JsonKey(fromJson: PaymentStatus.fromValue) PaymentStatus? paymentStatus,
    @Default(0) num averageScore,
    @Default(0) num attendanceRatePercent,
    @Default(false) bool isCluster,
    int? clusterGroupId,
    @JsonKey(fromJson: nonEmptyString) String? clusterGroupName,

    /// The next unpaid due date of this group and its sum; `null` when nothing is coming.
    @JsonKey(fromJson: parseDate) DateTime? upcomingDueDate,
    num? upcomingAmount,
  }) = _StudentGroupOverviewItem;

  factory StudentGroupOverviewItem.fromJson(Map<String, dynamic> json) =>
      _$StudentGroupOverviewItemFromJson(json);
}

Object? _readLeaveDate(Map<dynamic, dynamic> json, String key) =>
    json['leaveDate'] ?? json['leftDate'];
