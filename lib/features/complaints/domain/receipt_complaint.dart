import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A client's complaint about an online receipt (`nizom-docs/api/online-receipt.md`). Of a
/// wallet operation, or (since 2026-11-26) of a salary payout, then [personName] is the person who
/// was paid and [isPayout] is true.
class ReceiptComplaint {
  const ReceiptComplaint({
    required this.id,
    required this.text,
    required this.resolved,
    this.studentId,
    this.payrollRecordId,
    this.personName,
    this.operationType,
    this.amount,
    this.operationDate,
    this.cashierName,
    this.contactPhone,
    this.centerName,
    this.isPayout = false,
    this.resolvedByName,
    this.resolvedAt,
    this.resolutionNote,
    this.createdAt,
  });

  factory ReceiptComplaint.fromJson(Map<String, dynamic> json) {
    final type = nonEmptyString(json['operationType']);
    return ReceiptComplaint(
      id: looseInt(json['id']) ?? 0,
      text: trimmedString(json['text']),
      resolved: looseInt(json['status']) == 1,
      studentId: looseInt(json['studentId']),
      payrollRecordId: looseInt(json['payrollRecordId']),
      personName: nonEmptyString(json['studentName']),
      operationType: type,
      amount: looseNum(json['amount']),
      operationDate: parseDate(json['operationDate']),
      cashierName: nonEmptyString(json['cashierName']),
      contactPhone: nonEmptyString(json['contactPhone']),
      centerName: nonEmptyString(json['centerName']),
      isPayout: type == 'PayrollPayout' || json['payrollRecordId'] != null,
      resolvedByName: nonEmptyString(json['resolvedByName']),
      resolvedAt: parseDate(json['resolvedAt']),
      resolutionNote: nonEmptyString(json['resolutionNote']),
      createdAt: parseDate(json['createdAt']),
    );
  }

  final int id;
  final String text;

  /// `status` 1; a new complaint is 0.
  final bool resolved;

  /// `null` for a payout complaint.
  final int? studentId;

  /// Present on a salary payout complaint.
  final int? payrollRecordId;

  /// The student, or the person who was paid.
  final String? personName;

  /// The key of the operation (`TopUp`, `Withdraw`…), read through `WalletOperation.fromKey`.
  final String? operationType;
  final num? amount;
  final DateTime? operationDate;
  final String? cashierName;
  final String? contactPhone;

  /// The branch; matters to a SuperAdmin who sees all of them.
  final String? centerName;
  final bool isPayout;
  final String? resolvedByName;
  final DateTime? resolvedAt;
  final String? resolutionNote;
  final DateTime? createdAt;
}
