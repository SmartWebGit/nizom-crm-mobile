import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payment_state.dart';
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
    @JsonKey(fromJson: parseDate) DateTime? joinDate,

    /// The day the student pays and stands in the journal from: the join day or a later one.
    @JsonKey(fromJson: parseDate) DateTime? billingFromDate,
    @JsonKey(fromJson: PaymentStatus.fromValue) PaymentStatus? paymentStatus,

    /// `null` from an older server and for a mentor, who does not see the money: [paymentMark].
    @JsonKey(fromJson: PaymentState.fromValue) PaymentState? paymentState,

    /// The mean of the monthly sums of points (grades and bonuses), not a grade.
    @Default(0) num averageScore,
    @Default(0) num attendanceRatePercent,
    @Default(0) int presentCount,
    @Default(0) int lateCount,
    @Default(0) int absentCount,
    @Default(false) bool isCluster,
    int? clusterGroupId,
    @JsonKey(fromJson: nonEmptyString) String? clusterGroupName,
    @JsonKey(name: 'groupImagePath', fromJson: fileUrl) String? groupImageUrl,

    /// The course's picture, or the cluster's.
    @JsonKey(name: 'courseImagePath', fromJson: fileUrl) String? courseImageUrl,

    /// The next unpaid due date of this group and its sum; `null` when nothing is coming.
    @JsonKey(fromJson: parseDate) DateTime? upcomingDueDate,
    num? upcomingAmount,
  }) = _StudentGroupOverviewItem;

  const StudentGroupOverviewItem._();

  factory StudentGroupOverviewItem.fromJson(Map<String, dynamic> json) =>
      _$StudentGroupOverviewItemFromJson(json);

  /// Whether a past lesson has the student's mark: before that the percent and the points say nothing.
  bool get hasMarks => presentCount + lateCount + absentCount > 0;

  /// What to say about the payment; `null` where the money is hidden. An older server sends only
  /// [paymentStatus], where `paid` means "no overdue", so an upcoming due amount still renders as
  /// awaiting payment rather than paid.
  PaymentState? get paymentMark {
    if (paymentState != null || paymentStatus == null) return paymentState;
    if (upcomingDueDate != null && (upcomingAmount ?? 0) > 0) {
      return PaymentState.awaiting;
    }
    if (paymentStatus == PaymentStatus.paid) return PaymentState.paid;
    return PaymentState.overdue;
  }

  /// The subject of a cluster's group. The server calls it "Cluster — Subject", and here the
  /// cluster is already said above.
  String get subjectName {
    final name = groupName.trim();
    for (final prefix in [courseName, clusterGroupName ?? '']) {
      final start = '${prefix.trim()} — ';
      if (prefix.trim().isNotEmpty && name.startsWith(start)) {
        return name.substring(start.length).trim();
      }
    }
    return name;
  }
}

Object? _readLeaveDate(Map<dynamic, dynamic> json, String key) =>
    json['leaveDate'] ?? json['leftDate'];
