// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DebtRow _$DebtRowFromJson(Map<String, dynamic> json) => _DebtRow(
  studentId: (json['studentId'] as num?)?.toInt() ?? 0,
  studentName: json['studentName'] as String? ?? '',
  phoneNumber: nonEmptyString(json['phoneNumber']),
  guardianPhone: nonEmptyString(json['guardianPhone']),
  groupName: json['groupName'] as String? ?? '',
  balance: json['balance'] as num? ?? 0,
  exactBalance: json['exactBalance'] as num?,
  dueDate: parseDate(json['dueDate']),
  isOverdue: json['isOverdue'] as bool? ?? false,
);

_DebtSummary _$DebtSummaryFromJson(Map<String, dynamic> json) => _DebtSummary(
  uniqueDebtors: (json['uniqueDebtors'] as num?)?.toInt() ?? 0,
  totalBalance: json['totalBalance'] as num? ?? 0,
  overdueCount: (json['overdueCount'] as num?)?.toInt() ?? 0,
);
