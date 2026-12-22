// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_preview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JoinPreviewOption _$JoinPreviewOptionFromJson(Map<String, dynamic> json) =>
    _JoinPreviewOption(
      periodStart: parseDate(json['periodStart']),
      periodEnd: parseDate(json['periodEnd']),
      lessonsLeft: looseInt(json['lessonsLeft']),
      lessonsTotal: looseInt(json['lessonsTotal']),
      amount: json['amount'] as num?,
      exactAmount: json['exactAmount'] as num?,
    );

_JoinPreview _$JoinPreviewFromJson(Map<String, dynamic> json) => _JoinPreview(
  periodStart: parseDate(json['periodStart']),
  periodEnd: parseDate(json['periodEnd']),
  lessonsLeft: looseInt(json['lessonsLeft']),
  lessonsTotal: looseInt(json['lessonsTotal']),
  amount: json['amount'] as num?,
  discountAmount: json['discountAmount'] as num?,
  choiceRequired: json['choiceRequired'] as bool? ?? false,
  fullOption: json['fullOption'] == null
      ? null
      : JoinPreviewOption.fromJson(json['fullOption'] as Map<String, dynamic>),
  lessonsOption: json['lessonsOption'] == null
      ? null
      : JoinPreviewOption.fromJson(
          json['lessonsOption'] as Map<String, dynamic>,
        ),
  periodStatus: json['periodStatus'] == null
      ? JoinPeriodStatus.newCharge
      : JoinPeriodStatus.fromJson(json['periodStatus']),
);
