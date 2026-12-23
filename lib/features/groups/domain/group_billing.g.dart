// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_billing.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GroupBilling _$GroupBillingFromJson(Map<String, dynamic> json) =>
    _GroupBilling(
      currentPeriodStart: parseDay(json['currentPeriodStart']),
      currentPeriodEnd: parseDay(json['currentPeriodEnd']),
      nextPaymentDate: parseDay(json['nextPaymentDate']),
    );

_StudentBilling _$StudentBillingFromJson(Map<String, dynamic> json) =>
    _StudentBilling(
      currentPeriodStart: parseDay(json['currentPeriodStart']),
      currentPeriodEnd: parseDay(json['currentPeriodEnd']),
      currentAmount: looseNum(json['currentAmount']),
      isPaid: _isPaid(json['currentStatus']),
      unpaidDueAmount: json['unpaidDueAmount'] as num? ?? 0,
      nextPaymentDate: parseDay(json['nextPaymentDate']),
    );
