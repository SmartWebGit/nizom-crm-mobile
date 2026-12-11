// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upcoming_payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpcomingPayment _$UpcomingPaymentFromJson(Map<String, dynamic> json) =>
    _UpcomingPayment(
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      phoneNumber: nonEmptyString(json['phoneNumber']),
      guardianPhone: nonEmptyString(json['guardianPhone']),
      groupName: json['groupName'] as String? ?? '',
      dueDate: parseDate(json['dueDate']),
      amount: json['amount'] as num? ?? 0,
      walletBalance: json['walletBalance'] as num? ?? 0,
    );
