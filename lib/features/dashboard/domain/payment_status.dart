import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// "Payment status" of a month (`GET /api/Dashboard/payment-debt-status`,
/// `nizom-docs/api/payment-status.md`): who had to pay from the 1st to today and how much came.
/// The `upcoming*` fields are always 0 and are not read.
class PaymentStatus {
  const PaymentStatus({
    this.totalStudents = 0,
    this.paidStudents = 0,
    this.debtStudents = 0,
    this.expectedAmount = 0,
    this.paidAmount = 0,
    this.debtAmount = 0,
    this.paidPercentage = 0,
  });

  final int totalStudents;
  final int paidStudents;
  final int debtStudents;
  final num expectedAmount;
  final num paidAmount;
  final num debtAmount;
  final num paidPercentage;

  /// Reads `data` of the answer.
  factory PaymentStatus.fromJson(Map<String, dynamic> data) {
    final json = jsonObject(data['summary']) ?? const {};
    return PaymentStatus(
      totalStudents: looseInt(json['totalStudents']) ?? 0,
      paidStudents: looseInt(json['paidStudents']) ?? 0,
      debtStudents: looseInt(json['debtStudents']) ?? 0,
      expectedAmount: looseNum(json['expectedAmount']) ?? 0,
      paidAmount: looseNum(json['paidAmount']) ?? 0,
      debtAmount: looseNum(json['debtAmount']) ?? 0,
      paidPercentage: looseNum(json['paidPercentage']) ?? 0,
    );
  }
}
