// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_log.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WalletLog _$WalletLogFromJson(Map<String, dynamic> json) => _WalletLog(
  id: (json['id'] as num?)?.toInt() ?? 0,
  amount: json['amount'] as num? ?? 0,
  operation: WalletOperation.fromKey(json['typeKey'] as String?),
  type: nonEmptyString(json['type']),
  note: nonEmptyString(json['note']),
  forYear: (json['forYear'] as num?)?.toInt(),
  forMonth: (json['forMonth'] as num?)?.toInt(),
  groupName: nonEmptyString(json['groupName']),
  paymentMethod: PaymentMethod.fromValue(json['paymentMethod']),
  createdAt: parseDate(json['createdAt']),
  isReversed: json['isReversed'] as bool? ?? false,
  reversalReason: nonEmptyString(json['reversalReason']),
  clusterGroupName: nonEmptyString(json['clusterGroupName']),
  performedByUserId: (json['performedByUserId'] as num?)?.toInt(),
  performedByName: nonEmptyString(json['performedByName']),
  receiptCode: nonEmptyString(json['receiptCode']),
);
