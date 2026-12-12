// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activation_preview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActivationPreview _$ActivationPreviewFromJson(Map<String, dynamic> json) =>
    _ActivationPreview(
      choiceRequired: json['choiceRequired'] as bool? ?? false,
      studentCount: (json['studentCount'] as num?)?.toInt() ?? 0,
      billingStartDate: parseDate(json['billingStartDate']),
      activationDate: parseDate(json['activationDate']),
      fullPrice: json['fullPrice'] as num?,
      lessonsPeriodStart: parseDate(json['lessonsPeriodStart']),
      lessonsPeriodEnd: parseDate(json['lessonsPeriodEnd']),
      lessonsLeft: looseInt(json['lessonsLeft']),
      lessonsTotal: looseInt(json['lessonsTotal']),
      lessonsAmount: json['lessonsAmount'] as num?,
      activationError: nonEmptyString(json['activationError']),
    );
