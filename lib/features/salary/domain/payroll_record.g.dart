// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollRecord _$PayrollRecordFromJson(
  Map<String, dynamic> json,
) => _PayrollRecord(
  id: (json['id'] as num?)?.toInt() ?? 0,
  mentorId: (json['mentorId'] as num?)?.toInt(),
  employeeUserId: (json['employeeUserId'] as num?)?.toInt(),
  fullName: trimmedString(json['fullName']),
  imageUrl: fileUrl(json['imagePath']),
  centerName: nonEmptyString(json['centerName']),
  month: (json['month'] as num?)?.toInt() ?? 0,
  year: (json['year'] as num?)?.toInt() ?? 0,
  status: PayrollStatus.fromValue(json['status']),
  isStale: json['isStale'] as bool? ?? false,
  correctionWarnings: (json['correctionWarnings'] as num?)?.toInt() ?? 0,
  plannedWorkDays: (json['plannedWorkDays'] as num?)?.toInt(),
  workedDays: (json['workedDays'] as num?)?.toInt(),
  fixedAmount: json['fixedAmount'] as num? ?? 0,
  dailyAmount: json['dailyAmount'] as num? ?? 0,
  hourlyAmount: json['hourlyAmount'] as num? ?? 0,
  perLessonAmount: json['perLessonAmount'] as num? ?? 0,
  perGroupAmount: json['perGroupAmount'] as num? ?? 0,
  percentageAmount: json['percentageAmount'] as num? ?? 0,
  totalHours: json['totalHours'] as num? ?? 0,
  totalGroup: json['totalGroup'] as num? ?? 0,
  totalStudentPayments: json['totalStudentPayments'] as num? ?? 0,
  bonusAmount: json['bonusAmount'] as num? ?? 0,
  fineAmount: json['fineAmount'] as num? ?? 0,
  advanceDeduction: json['advanceDeduction'] as num? ?? 0,
  debtCarriedIn: json['debtCarriedIn'] as num? ?? 0,
  debtCarriedOut: json['debtCarriedOut'] as num? ?? 0,
  correctionsAmount: json['correctionsAmount'] as num? ?? 0,
  grossAmount: json['grossAmount'] as num? ?? 0,
  netAmount: json['netAmount'] as num? ?? 0,
  roundedNetAmount: json['roundedNetAmount'] as num?,
  paymentMethod: PaymentMethod.fromValue(json['paymentMethod']),
  approvedDate: parseDate(json['approvedDate']),
  paidDate: parseDate(json['paidDate']),
  receiptCode: nonEmptyString(json['receiptCode']),
  lines:
      (_knownLines(json, 'lines') as List<dynamic>?)
          ?.map((e) => PayrollLine.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PayrollLine>[],
  adjustments:
      (_knownAdjustments(json, 'adjustments') as List<dynamic>?)
          ?.map((e) => PayrollAdjustment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PayrollAdjustment>[],
  events:
      (_knownEvents(json, 'events') as List<dynamic>?)
          ?.map((e) => PayrollEvent.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PayrollEvent>[],
  groups:
      (objectList(json, 'groups') as List<dynamic>?)
          ?.map((e) => PayrollGroup.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PayrollGroup>[],
  substitutions:
      (objectList(json, 'substitutions') as List<dynamic>?)
          ?.map((e) => PayrollSubstitution.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PayrollSubstitution>[],
);
