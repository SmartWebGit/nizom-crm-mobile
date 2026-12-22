// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_preview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransferSource _$TransferSourceFromJson(Map<String, dynamic> json) =>
    _TransferSource(
      lessonsPassed: looseInt(json['lessonsPassed']),
      lessonsTotal: looseInt(json['lessonsTotal']),
      keptAmount: json['keptAmount'] as num? ?? 0,
      debtAmount: json['debtAmount'] as num? ?? 0,
      movedAmount: json['movedAmount'] as num? ?? 0,
      waivableAmount: json['waivableAmount'] as num? ?? 0,
    );

_TransferTarget _$TransferTargetFromJson(Map<String, dynamic> json) =>
    _TransferTarget(
      lessonsLeft: looseInt(json['lessonsLeft']),
      lessonsTotal: looseInt(json['lessonsTotal']),
      amount: json['amount'] as num? ?? 0,
      maxManualAmount: json['maxManualAmount'] as num? ?? 0,
      maxAffordableManualAmount: json['maxAffordableManualAmount'] as num?,
      fullAmount: json['fullAmount'] as num?,
      lessonsAmount: json['lessonsAmount'] as num?,
    );

_TransferWallet _$TransferWalletFromJson(Map<String, dynamic> json) =>
    _TransferWallet(
      balanceAfter: json['balanceAfter'] as num? ?? 0,
      shortfall: json['shortfall'] as num? ?? 0,
    );

_TransferStudent _$TransferStudentFromJson(Map<String, dynamic> json) =>
    _TransferStudent(
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      studentName: json['studentName'] as String? ?? '',
      canTransfer: json['canTransfer'] as bool? ?? false,
      warnings:
          (json['warnings'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      fingerprint: json['fingerprint'] as String?,
      source: json['source'] == null
          ? null
          : TransferSource.fromJson(json['source'] as Map<String, dynamic>),
      target: json['target'] == null
          ? null
          : TransferTarget.fromJson(json['target'] as Map<String, dynamic>),
      wallet: json['wallet'] == null
          ? null
          : TransferWallet.fromJson(json['wallet'] as Map<String, dynamic>),
    );

_TransferPreview _$TransferPreviewFromJson(Map<String, dynamic> json) =>
    _TransferPreview(
      students:
          (json['students'] as List<dynamic>?)
              ?.map((e) => TransferStudent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

_TransferResult _$TransferResultFromJson(Map<String, dynamic> json) =>
    _TransferResult(
      movedCount: (json['movedCount'] as num?)?.toInt() ?? 0,
      students:
          (json['students'] as List<dynamic>?)
              ?.map(
                (e) =>
                    TransferResultStudent.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );

_TransferResultStudent _$TransferResultStudentFromJson(
  Map<String, dynamic> json,
) => _TransferResultStudent(
  targetShortfall: json['targetShortfall'] as num? ?? 0,
);
