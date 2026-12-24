// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_flow_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashFlowRow _$CashFlowRowFromJson(Map<String, dynamic> json) => _CashFlowRow(
  id: (json['id'] as num?)?.toInt() ?? 0,
  studentId: (json['studentId'] as num?)?.toInt(),
  fullName: nonEmptyString(json['fullName']),
  accountCode: nonEmptyString(json['accountCode']),
  amount: json['amount'] as num? ?? 0,
  typeKey: json['typeKey'] as String? ?? '',
  type: nonEmptyString(json['type']),
  note: nonEmptyString(json['note']),
  createdAt: parseDate(json['createdAt']),
  hasTime: json['hasTime'] as bool? ?? true,
  category: TransactionCategory.fromValue(json['category']),
  performedByUserId: (json['performedByUserId'] as num?)?.toInt(),
  performedByName: nonEmptyString(json['performedByName']),
  paymentMethod: PaymentMethod.fromValue(json['paymentMethod']),
  isReversed: json['isReversed'] as bool? ?? false,
  reversesTransactionId: (json['reversesTransactionId'] as num?)?.toInt(),
  reversalReason: nonEmptyString(json['reversalReason']),
  receiptCode: nonEmptyString(json['receiptCode']),
  recipientType: CashRecipientType.fromKey(json['recipientType']),
  recipientId: (json['recipientId'] as num?)?.toInt(),
  groups:
      (objectList(json, 'groups') as List<dynamic>?)
          ?.map((e) => StudentGroupLink.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <StudentGroupLink>[],
  auditEntityType: nonEmptyString(json['auditEntityType']),
  auditEntityId: (json['auditEntityId'] as num?)?.toInt(),
);
