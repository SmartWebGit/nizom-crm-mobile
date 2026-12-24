import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';

part 'cash_control_issues.freezed.dart';
part 'cash_control_issues.g.dart';

/// Why a payment SMS did not reach the client, in the words of the web (`getSmsProblemReason`).
enum SmsProblemReason {
  noPhone,
  disabled,
  invalidPhone,
  demoCenter,
  noBalance,
  failed,
  undelivered,
  expired,
  notSent,
}

/// A payment SMS that did not reach the client (`GET /api/CashControl/sms-problems`): the manager
/// sees it as the client could not check the cash desk.
@Freezed(toJson: false)
abstract class SmsProblem with _$SmsProblem {
  const factory SmsProblem({
    @JsonKey(defaultValue: 0) required int smsLogId,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,

    /// `5` top-up, `16` refund, `17` cancellation.
    @JsonKey(fromJson: SmsEventType.parse) SmsEventType? eventType,
    int? studentId,

    /// Already with "Parent: " in front for a parent.
    @JsonKey(fromJson: nonEmptyString) String? recipientName,
    @JsonKey(fromJson: nonEmptyString) String? phoneNumber,

    /// `SmsLogStatus`: `1` failed, `2` blocked (no SMS balance), `4` skipped.
    int? status,

    /// `SmsSkipReason`: `0` no phone, `1` and `2` switched off, `3` bad number, `5` demo branch.
    int? skipReason,

    /// `SmsDeliveryStatus`: `2` undelivered, `3` expired.
    int? deliveryStatus,
  }) = _SmsProblem;

  const SmsProblem._();

  factory SmsProblem.fromJson(Map<String, dynamic> json) =>
      _$SmsProblemFromJson(json);

  SmsProblemReason get reason {
    if (status == 4) {
      return switch (skipReason) {
        0 => SmsProblemReason.noPhone,
        1 || 2 => SmsProblemReason.disabled,
        3 => SmsProblemReason.invalidPhone,
        5 => SmsProblemReason.demoCenter,
        _ => SmsProblemReason.notSent,
      };
    }
    if (status == 2) return SmsProblemReason.noBalance;
    if (status == 1) return SmsProblemReason.failed;
    return switch (deliveryStatus) {
      2 => SmsProblemReason.undelivered,
      3 => SmsProblemReason.expired,
      _ => SmsProblemReason.notSent,
    };
  }
}

/// What makes a phone number suspicious (`reason` of `GET /api/CashControl/suspicious-phones`).
enum SuspiciousPhoneReason {
  employeePhone,
  sharedStudentPhone,
  recentlyChanged;

  static SuspiciousPhoneReason? fromValue(Object? value) =>
      value is int && value >= 0 && value < values.length
      ? values[value]
      : null;
}

/// A student or a parent who has the suspicious number.
@Freezed(toJson: false)
abstract class SuspiciousPhoneStudent with _$SuspiciousPhoneStudent {
  const factory SuspiciousPhoneStudent({
    int? studentId,
    @JsonKey(fromJson: nonEmptyString) String? studentName,
    @Default(false) bool isGuardianPhone,
  }) = _SuspiciousPhoneStudent;

  factory SuspiciousPhoneStudent.fromJson(Map<String, dynamic> json) =>
      _$SuspiciousPhoneStudentFromJson(json);
}

/// A suspicious number and whose it is (`GET /api/CashControl/suspicious-phones`).
@Freezed(toJson: false)
abstract class SuspiciousPhone with _$SuspiciousPhone {
  const factory SuspiciousPhone({
    @JsonKey(fromJson: nonEmptyString) String? phone,
    @JsonKey(fromJson: SuspiciousPhoneReason.fromValue)
    SuspiciousPhoneReason? reason,
    @JsonKey(fromJson: nonEmptyString) String? employeeName,
    @JsonKey(fromJson: nonEmptyString) String? oldPhone,
    @JsonKey(fromJson: parseDate) DateTime? changedAt,
    @JsonKey(fromJson: nonEmptyString) String? changedByName,
    @JsonKey(readValue: objectList)
    @Default(<SuspiciousPhoneStudent>[])
    List<SuspiciousPhoneStudent> students,
  }) = _SuspiciousPhone;

  factory SuspiciousPhone.fromJson(Map<String, dynamic> json) =>
      _$SuspiciousPhoneFromJson(json);
}

/// What is wrong with a monthly charge (`kind` of `GET /api/CashControl/charge-anomalies`).
enum ChargeAnomalyKind {
  duplicateCharge,
  amountMismatch,
  chargedAfterLeaving,
  inconsistentCycle;

  static ChargeAnomalyKind? fromValue(Object? value) =>
      value is int && value >= 0 && value < values.length
      ? values[value]
      : null;
}

/// A monthly charge that looks wrong (`GET /api/CashControl/charge-anomalies`).
@Freezed(toJson: false)
abstract class ChargeAnomaly with _$ChargeAnomaly {
  const factory ChargeAnomaly({
    @JsonKey(fromJson: ChargeAnomalyKind.fromValue) ChargeAnomalyKind? kind,
    int? studentId,
    @JsonKey(fromJson: nonEmptyString) String? studentName,

    /// A course group or a cluster group: one of the two.
    int? groupId,
    int? clusterGroupId,
    @JsonKey(fromJson: nonEmptyString) String? groupName,
    @JsonKey(fromJson: parseDate) DateTime? periodStart,

    /// The day the next period starts.
    @JsonKey(fromJson: parseDate) DateTime? periodEnd,
    @Default(0) num cycleAmount,

    /// [cycleAmount] before a transfer rounded it to whole somoni; `null`: it was not rounded.
    num? exactCycleAmount,
    num? chargedAmount,
    @JsonKey(fromJson: parseDate) DateTime? leftDate,
    @JsonKey(readValue: objectList)
    @Default(<CashEntry>[])
    List<CashEntry> charges,
  }) = _ChargeAnomaly;

  factory ChargeAnomaly.fromJson(Map<String, dynamic> json) =>
      _$ChargeAnomalyFromJson(json);
}

/// A student who goes to the lessons while their days are not paid
/// (`GET /api/CashControl/attending-not-paying`).
@Freezed(toJson: false)
abstract class AttendingNotPaying with _$AttendingNotPaying {
  const factory AttendingNotPaying({
    int? studentId,
    @JsonKey(fromJson: nonEmptyString) String? studentName,

    /// A course group or a cluster group: one of the two.
    int? groupId,
    int? clusterGroupId,
    @JsonKey(fromJson: nonEmptyString) String? groupName,
    @Default(0) int attendedLessons,
    @Default(0) int unpaidLessons,
    @JsonKey(fromJson: parseDate) DateTime? firstUnpaidDate,
    @JsonKey(fromJson: parseDate) DateTime? lastUnpaidDate,

    /// Some of the days have no billing period at all: nothing was charged, the strongest signal.
    @Default(false) bool hasLessonsWithoutBilling,
    @Default(0) num overdueAmount,
    @Default(0) num walletBalance,
  }) = _AttendingNotPaying;

  factory AttendingNotPaying.fromJson(Map<String, dynamic> json) =>
      _$AttendingNotPayingFromJson(json);
}

/// An expense paid out of the cash desk (`GET /api/CashControl/expenses`).
@Freezed(toJson: false)
abstract class CashExpense with _$CashExpense {
  const factory CashExpense({
    @JsonKey(defaultValue: 0) required int transactionId,
    @JsonKey(fromJson: parseDate) DateTime? transactionDate,

    /// The backend's `TransactionCategory`; the payroll ones are not pickable by hand.
    @JsonKey(fromJson: TransactionCategory.fromValue)
    TransactionCategory? category,
    @Default(0) num amount,
    @JsonKey(fromJson: nonEmptyString) String? description,
    @JsonKey(fromJson: nonEmptyString) String? createdByName,
    @Default(false) bool receiptPrinted,
  }) = _CashExpense;

  factory CashExpense.fromJson(Map<String, dynamic> json) =>
      _$CashExpenseFromJson(json);
}
