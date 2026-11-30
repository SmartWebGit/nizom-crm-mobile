import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'student_payment_summary.freezed.dart';
part 'student_payment_summary.g.dart';

/// What the student owes (`GET /api/Student/{id}/payment-summary`), in total and per group.
@Freezed(toJson: false)
abstract class StudentPaymentSummary with _$StudentPaymentSummary {
  const factory StudentPaymentSummary({
    @JsonKey(fromJson: parseDate) DateTime? dueDate,

    /// `totals.isOverdue` in the response.
    @JsonKey(readValue: _readTotalsOverdue) @Default(false) bool isOverdue,
    @Default(0) num previousDebt,
    @Default(0) num totalDue,
    @JsonKey(readValue: objectList) @Default([]) List<StudentPaymentItem> items,
  }) = _StudentPaymentSummary;

  factory StudentPaymentSummary.fromJson(Map<String, dynamic> json) =>
      _$StudentPaymentSummaryFromJson(json);
}

/// One group's charge in [StudentPaymentSummary].
@Freezed(toJson: false)
abstract class StudentPaymentItem with _$StudentPaymentItem {
  const factory StudentPaymentItem({
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(defaultValue: 0) required num originalAmount,
    @JsonKey(defaultValue: 0) required num discountAmount,
    @JsonKey(defaultValue: 0) required num paidAmount,
    @JsonKey(defaultValue: 0) required num balance,
    int? groupId,
    int? clusterGroupId,
    @Default(false) bool isCluster,
    @JsonKey(fromJson: parseDate) DateTime? dueDate,
    @Default(false) bool isOverdue,
  }) = _StudentPaymentItem;

  const StudentPaymentItem._();

  factory StudentPaymentItem.fromJson(Map<String, dynamic> json) =>
      _$StudentPaymentItemFromJson(json);

  num get netAmount => originalAmount - discountAmount;
}

Object? _readTotalsOverdue(Map<dynamic, dynamic> json, String key) =>
    jsonObject(json['totals'])?['isOverdue'];
