// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_close.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollIssue _$PayrollIssueFromJson(Map<String, dynamic> json) =>
    _PayrollIssue(
      code: _code(json['code']),
      level: PayrollCloseLevel.fromValue(json['level']),
      count: (json['count'] as num?)?.toInt(),
      dates: json['dates'] == null ? const <DateTime>[] : _days(json['dates']),
    );

_PayrollCloseRow _$PayrollCloseRowFromJson(Map<String, dynamic> json) =>
    _PayrollCloseRow(
      recordId: (json['recordId'] as num?)?.toInt(),
      mentorId: (json['mentorId'] as num?)?.toInt(),
      employeeUserId: (json['employeeUserId'] as num?)?.toInt(),
      fullName: trimmedString(json['fullName']),
      imageUrl: fileUrl(json['imagePath']),
      status: _status(json['status']),
      level: PayrollCloseLevel.fromValue(json['level']),
      nextAction: PayrollCloseAction.fromValue(json['nextAction']),
      grossAmount: json['grossAmount'] as num? ?? 0,
      netAmount: json['netAmount'] as num? ?? 0,
      roundedNetAmount: json['roundedNetAmount'] as num?,
      issues:
          (_knownIssues(json, 'issues') as List<dynamic>?)
              ?.map((e) => PayrollIssue.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PayrollIssue>[],
    );

_PayrollCloseTotals _$PayrollCloseTotalsFromJson(Map<String, dynamic> json) =>
    _PayrollCloseTotals(
      staffCount: (json['staffCount'] as num?)?.toInt() ?? 0,
      notCalculatedCount: (json['notCalculatedCount'] as num?)?.toInt() ?? 0,
      calculatedCount: (json['calculatedCount'] as num?)?.toInt() ?? 0,
      approvedCount: (json['approvedCount'] as num?)?.toInt() ?? 0,
      paidCount: (json['paidCount'] as num?)?.toInt() ?? 0,
      calculatedNetAmount: json['calculatedNetAmount'] as num? ?? 0,
      approvedNetAmount: json['approvedNetAmount'] as num? ?? 0,
      paidNetAmount: json['paidNetAmount'] as num? ?? 0,
      totalNetAmount: json['totalNetAmount'] as num? ?? 0,
      calculatedRoundedNetAmount: json['calculatedRoundedNetAmount'] as num?,
    );

_PayrollMonthClose _$PayrollMonthCloseFromJson(Map<String, dynamic> json) =>
    _PayrollMonthClose(
      isClosed: json['isClosed'] as bool? ?? false,
      totals: json['totals'] == null
          ? const PayrollCloseTotals()
          : PayrollCloseTotals.fromJson(json['totals'] as Map<String, dynamic>),
      rows:
          (objectList(json, 'rows') as List<dynamic>?)
              ?.map((e) => PayrollCloseRow.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PayrollCloseRow>[],
      mentorsWithoutContract:
          (objectList(json, 'mentorsWithoutContract') as List<dynamic>?)
              ?.map(
                (e) => PayrollUnpaidMentor.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <PayrollUnpaidMentor>[],
    );
