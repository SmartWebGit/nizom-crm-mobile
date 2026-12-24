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

    /// The unpaid months before this one, oldest first; their [StudentPaymentItem.balance] add up
    /// to [previousDebt].
    @JsonKey(readValue: objectList)
    @Default([])
    List<StudentPaymentItem> previousDebtItems,
  }) = _StudentPaymentSummary;

  factory StudentPaymentSummary.fromJson(Map<String, dynamic> json) =>
      _$StudentPaymentSummaryFromJson(json);
}

/// An unpaid month to forgive: a course group's or a cluster group's, never both.
typedef DebtCharge = ({int? cycleId, int? clusterCycleId});

/// One month to pay of one group (or cluster cohort) in [StudentPaymentSummary].
@Freezed(toJson: false)
abstract class StudentPaymentItem with _$StudentPaymentItem {
  const factory StudentPaymentItem({
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(defaultValue: 0) required num originalAmount,
    @JsonKey(defaultValue: 0) required num discountAmount,
    @JsonKey(defaultValue: 0) required num paidAmount,

    /// What was charged for the month (since 2026-11-27): less than [netAmount] for a first month
    /// joined late or after a transfer. `null` from an older server.
    num? amount,

    /// What is still to pay for the month (`amount - paidAmount`); `0` once paid.
    @JsonKey(defaultValue: 0) required num balance,
    int? groupId,
    int? clusterGroupId,
    @Default(false) bool isCluster,
    @JsonKey(fromJson: parseDate) DateTime? dueDate,
    @Default(false) bool isOverdue,

    /// The days the charge is for (since 2026-12-21); [periodEnd] is the day the next period
    /// starts. They tell two charges of one group in one month apart. `null`: not charged yet.
    @JsonKey(fromJson: parseDate) DateTime? periodStart,
    @JsonKey(fromJson: parseDate) DateTime? periodEnd,

    /// The month of the charge (since 2026-12-02); `null` from an older server.
    int? year,
    int? month,

    /// The unpaid month's id, for forgiving it (`POST /api/DebtWriteOffs`); `null` from an older
    /// server.
    int? cycleId,

    /// The same for a month of a cluster group; a row has one of the two.
    int? clusterCycleId,

    /// The server allows forgiving this month: unpaid, no money moved, the group over or the
    /// student gone from it (`nizom-docs/api/debt-write-offs.md`).
    @Default(false) bool canWriteOff,
  }) = _StudentPaymentItem;

  const StudentPaymentItem._();

  factory StudentPaymentItem.fromJson(Map<String, dynamic> json) =>
      _$StudentPaymentItemFromJson(json);

  /// What `POST /api/DebtWriteOffs` takes for the row; `null`: nothing was charged yet.
  DebtCharge? get charge => cycleId != null
      ? (cycleId: cycleId, clusterCycleId: null)
      : clusterCycleId != null
      ? (cycleId: null, clusterCycleId: clusterCycleId)
      : null;

  num get netAmount => originalAmount - discountAmount;

  /// The month's sum as charged, or the price less the discount from an older server.
  num get charged => amount ?? netAmount;

  bool get isPaid => balance <= 0;
}

Object? _readTotalsOverdue(Map<dynamic, dynamic> json, String key) =>
    jsonObject(json['totals'])?['isOverdue'];
