// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_student.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GroupStudent _$GroupStudentFromJson(Map<String, dynamic> json) =>
    _GroupStudent(
      studentId: (_readStudentField(json, 'studentId') as num?)?.toInt() ?? 0,
      fullName: _readStudentField(json, 'fullName') as String? ?? '',
      imageUrl: fileUrl(_readStudentField(json, 'imageUrl')),
      joinDate: parseDate(_readJoinDate(json, 'joinDate')),
      isLeft: json['isLeft'] as bool? ?? false,
      discountId: looseInt(_readDiscountField(json, 'discountId')),
      discountAmount: looseNum(_readDiscountField(json, 'discountAmount')),
      paymentState: PaymentState.fromValue(
        _readStudentField(json, 'paymentState'),
      ),
      upcomingDueDate: parseDate(_readStudentField(json, 'upcomingDueDate')),
      upcomingAmount: looseNum(_readStudentField(json, 'upcomingAmount')),
      billing: _parseBilling(_readStudentField(json, 'billing')),
    );

_LeftGroupStudent _$LeftGroupStudentFromJson(Map<String, dynamic> json) =>
    _LeftGroupStudent(
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      imageUrl: fileUrl(json['imagePath']),
      leftDate: parseDate(json['leftDate']),
      leftReason: nonEmptyString(json['leftReason']),
    );
