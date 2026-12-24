// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_control_issues.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SmsProblem _$SmsProblemFromJson(Map<String, dynamic> json) => _SmsProblem(
  smsLogId: (json['smsLogId'] as num?)?.toInt() ?? 0,
  createdAt: parseDate(json['createdAt']),
  eventType: SmsEventType.parse(json['eventType']),
  studentId: (json['studentId'] as num?)?.toInt(),
  recipientName: nonEmptyString(json['recipientName']),
  phoneNumber: nonEmptyString(json['phoneNumber']),
  status: (json['status'] as num?)?.toInt(),
  skipReason: (json['skipReason'] as num?)?.toInt(),
  deliveryStatus: (json['deliveryStatus'] as num?)?.toInt(),
);

_SuspiciousPhoneStudent _$SuspiciousPhoneStudentFromJson(
  Map<String, dynamic> json,
) => _SuspiciousPhoneStudent(
  studentId: (json['studentId'] as num?)?.toInt(),
  studentName: nonEmptyString(json['studentName']),
  isGuardianPhone: json['isGuardianPhone'] as bool? ?? false,
);

_SuspiciousPhone _$SuspiciousPhoneFromJson(Map<String, dynamic> json) =>
    _SuspiciousPhone(
      phone: nonEmptyString(json['phone']),
      reason: SuspiciousPhoneReason.fromValue(json['reason']),
      employeeName: nonEmptyString(json['employeeName']),
      oldPhone: nonEmptyString(json['oldPhone']),
      changedAt: parseDate(json['changedAt']),
      changedByName: nonEmptyString(json['changedByName']),
      students:
          (objectList(json, 'students') as List<dynamic>?)
              ?.map(
                (e) =>
                    SuspiciousPhoneStudent.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <SuspiciousPhoneStudent>[],
    );

_ChargeAnomaly _$ChargeAnomalyFromJson(Map<String, dynamic> json) =>
    _ChargeAnomaly(
      kind: ChargeAnomalyKind.fromValue(json['kind']),
      studentId: (json['studentId'] as num?)?.toInt(),
      studentName: nonEmptyString(json['studentName']),
      groupId: (json['groupId'] as num?)?.toInt(),
      clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
      groupName: nonEmptyString(json['groupName']),
      periodStart: parseDate(json['periodStart']),
      periodEnd: parseDate(json['periodEnd']),
      cycleAmount: json['cycleAmount'] as num? ?? 0,
      exactCycleAmount: json['exactCycleAmount'] as num?,
      chargedAmount: json['chargedAmount'] as num?,
      leftDate: parseDate(json['leftDate']),
      charges:
          (objectList(json, 'charges') as List<dynamic>?)
              ?.map((e) => CashEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CashEntry>[],
    );

_AttendingNotPaying _$AttendingNotPayingFromJson(Map<String, dynamic> json) =>
    _AttendingNotPaying(
      studentId: (json['studentId'] as num?)?.toInt(),
      studentName: nonEmptyString(json['studentName']),
      groupId: (json['groupId'] as num?)?.toInt(),
      clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
      groupName: nonEmptyString(json['groupName']),
      attendedLessons: (json['attendedLessons'] as num?)?.toInt() ?? 0,
      unpaidLessons: (json['unpaidLessons'] as num?)?.toInt() ?? 0,
      firstUnpaidDate: parseDate(json['firstUnpaidDate']),
      lastUnpaidDate: parseDate(json['lastUnpaidDate']),
      hasLessonsWithoutBilling:
          json['hasLessonsWithoutBilling'] as bool? ?? false,
      overdueAmount: json['overdueAmount'] as num? ?? 0,
      walletBalance: json['walletBalance'] as num? ?? 0,
    );

_CashExpense _$CashExpenseFromJson(Map<String, dynamic> json) => _CashExpense(
  transactionId: (json['transactionId'] as num?)?.toInt() ?? 0,
  transactionDate: parseDate(json['transactionDate']),
  category: TransactionCategory.fromValue(json['category']),
  amount: json['amount'] as num? ?? 0,
  description: nonEmptyString(json['description']),
  createdByName: nonEmptyString(json['createdByName']),
  receiptPrinted: json['receiptPrinted'] as bool? ?? false,
);
