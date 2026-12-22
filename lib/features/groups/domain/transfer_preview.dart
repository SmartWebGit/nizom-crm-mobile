import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'transfer_preview.freezed.dart';
part 'transfer_preview.g.dart';

/// Course groups and cluster groups move students the same way; only the route and the names of
/// the two ids differ.
enum TransferKind {
  group(
    path: '/StudentGroup/transfer',
    sourceKey: 'sourceGroupId',
    targetKey: 'targetGroupId',
  ),
  cohort(
    path: '/ClusterGroup/transfer',
    sourceKey: 'sourceClusterGroupId',
    targetKey: 'targetClusterGroupId',
  );

  const TransferKind({
    required this.path,
    required this.sourceKey,
    required this.targetKey,
  });

  final String path;
  final String sourceKey;
  final String targetKey;
}

/// What the group the student leaves does with its current charge.
@Freezed(toJson: false)
abstract class TransferSource with _$TransferSource {
  const factory TransferSource({
    @JsonKey(fromJson: looseInt) int? lessonsPassed,
    @JsonKey(fromJson: looseInt) int? lessonsTotal,

    /// Stays with the old group, for the lessons before the transfer day.
    @JsonKey(defaultValue: 0) required num keptAmount,

    /// Still owed to the old group for the lessons passed.
    @JsonKey(defaultValue: 0) required num debtAmount,

    /// Goes back to the wallet.
    @JsonKey(defaultValue: 0) required num movedAmount,

    /// What "don't charge for the lessons passed" would let go.
    @JsonKey(defaultValue: 0) required num waivableAmount,
  }) = _TransferSource;

  factory TransferSource.fromJson(Map<String, dynamic> json) =>
      _$TransferSourceFromJson(json);
}

/// What the new group charges for the first period.
@Freezed(toJson: false)
abstract class TransferTarget with _$TransferTarget {
  const TransferTarget._();

  const factory TransferTarget({
    @JsonKey(fromJson: looseInt) int? lessonsLeft,
    @JsonKey(fromJson: looseInt) int? lessonsTotal,

    /// What will be charged: the calculated or the manager's own amount.
    @JsonKey(defaultValue: 0) required num amount,
    @JsonKey(defaultValue: 0) required num maxManualAmount,

    /// The same, also limited by the money there is.
    num? maxAffordableManualAmount,

    /// Both sums of "in full / for the lessons left"; `null` when there is nothing to choose.
    num? fullAmount,
    num? lessonsAmount,
  }) = _TransferTarget;

  factory TransferTarget.fromJson(Map<String, dynamic> json) =>
      _$TransferTargetFromJson(json);

  /// The most a manager may type.
  num get manualLimit => maxAffordableManualAmount ?? maxManualAmount;

  bool get hasChoice =>
      fullAmount != null &&
      lessonsAmount != null &&
      fullAmount != lessonsAmount;
}

@Freezed(toJson: false)
abstract class TransferWallet with _$TransferWallet {
  const factory TransferWallet({
    @JsonKey(defaultValue: 0) required num balanceAfter,

    /// How much will be missing: it becomes a debt in the new group.
    @JsonKey(defaultValue: 0) required num shortfall,
  }) = _TransferWallet;

  factory TransferWallet.fromJson(Map<String, dynamic> json) =>
      _$TransferWalletFromJson(json);
}

/// One student's part of the preview.
@Freezed(toJson: false)
abstract class TransferStudent with _$TransferStudent {
  const TransferStudent._();

  const factory TransferStudent({
    @JsonKey(defaultValue: 0) required int studentId,
    @JsonKey(defaultValue: '') required String studentName,

    /// `false`: the student is skipped, [warnings] say why.
    @JsonKey(defaultValue: false) required bool canTransfer,
    @JsonKey(defaultValue: <String>[]) required List<String> warnings,

    /// Sent back on confirm.
    String? fingerprint,
    TransferSource? source,
    TransferTarget? target,
    TransferWallet? wallet,
  }) = _TransferStudent;

  factory TransferStudent.fromJson(Map<String, dynamic> json) =>
      _$TransferStudentFromJson(json);

  bool get movable => canTransfer && fingerprint != null;
}

/// `POST .../transfer/preview`: saves nothing.
@Freezed(toJson: false)
abstract class TransferPreview with _$TransferPreview {
  const TransferPreview._();

  const factory TransferPreview({
    @JsonKey(defaultValue: <TransferStudent>[])
    required List<TransferStudent> students,
  }) = _TransferPreview;

  factory TransferPreview.fromJson(Map<String, dynamic> json) =>
      _$TransferPreviewFromJson(json);

  List<TransferStudent> get movable => [
    for (final student in students)
      if (student.movable) student,
  ];
}

/// One transaction for the whole batch: everyone counted here was moved.
@Freezed(toJson: false)
abstract class TransferResult with _$TransferResult {
  const TransferResult._();

  const factory TransferResult({
    @JsonKey(defaultValue: 0) required int movedCount,
    @JsonKey(defaultValue: <TransferResultStudent>[])
    required List<TransferResultStudent> students,
  }) = _TransferResult;

  factory TransferResult.fromJson(Map<String, dynamic> json) =>
      _$TransferResultFromJson(json);

  /// How many the new group still waits for money from.
  int get shortCount =>
      students.where((student) => student.targetShortfall > 0).length;
}

@Freezed(toJson: false)
abstract class TransferResultStudent with _$TransferResultStudent {
  const factory TransferResultStudent({
    @JsonKey(defaultValue: 0) required num targetShortfall,
  }) = _TransferResultStudent;

  factory TransferResultStudent.fromJson(Map<String, dynamic> json) =>
      _$TransferResultStudentFromJson(json);
}
