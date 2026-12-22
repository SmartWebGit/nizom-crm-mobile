import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';

part 'join_preview.freezed.dart';
part 'join_preview.g.dart';

/// Whether joining today makes a new charge for the current period.
enum JoinPeriodStatus {
  /// A new charge: the person may choose how much.
  newCharge,

  /// The period is already paid: nothing is charged.
  paid,

  /// A charge for the period already waits: it stays as it is.
  invoiced;

  static JoinPeriodStatus fromJson(Object? value) => switch (value) {
    'Paid' => paid,
    'Invoiced' => invoiced,
    _ => newCharge,
  };
}

/// One way to charge the current period: the sum, the days it covers and the lessons counted.
@Freezed(toJson: false)
abstract class JoinPreviewOption with _$JoinPreviewOption {
  const factory JoinPreviewOption({
    @JsonKey(fromJson: parseDate) DateTime? periodStart,

    /// The day the next period starts: this one runs to the day before.
    @JsonKey(fromJson: parseDate) DateTime? periodEnd,
    @JsonKey(fromJson: looseInt) int? lessonsLeft,
    @JsonKey(fromJson: looseInt) int? lessonsTotal,
    num? amount,

    /// The same sum before rounding to a whole somoni.
    num? exactAmount,
  }) = _JoinPreviewOption;

  factory JoinPreviewOption.fromJson(Map<String, dynamic> json) =>
      _$JoinPreviewOptionFromJson(json);
}

/// What adding or returning a student today charges for the current period (`join-preview` of a
/// group and of a cluster group, `student-groups.md`).
@Freezed(toJson: false)
abstract class JoinPreview with _$JoinPreview {
  const JoinPreview._();

  const factory JoinPreview({
    @JsonKey(fromJson: parseDate) DateTime? periodStart,
    @JsonKey(fromJson: parseDate) DateTime? periodEnd,
    @JsonKey(fromJson: looseInt) int? lessonsLeft,
    @JsonKey(fromJson: looseInt) int? lessonsTotal,
    num? amount,
    num? discountAmount,

    /// The group started today with an earlier billing start: the choice is mandatory.
    @JsonKey(defaultValue: false) required bool choiceRequired,
    JoinPreviewOption? fullOption,
    JoinPreviewOption? lessonsOption,
    @JsonKey(fromJson: JoinPeriodStatus.fromJson)
    @Default(JoinPeriodStatus.newCharge)
    JoinPeriodStatus periodStatus,
  }) = _JoinPreview;

  factory JoinPreview.fromJson(Map<String, dynamic> json) =>
      _$JoinPreviewFromJson(json);

  /// There is something to choose between: a new charge with two different sums, or the server
  /// insists on an answer.
  bool get hasChoice =>
      choiceRequired ||
      (periodStatus == JoinPeriodStatus.newCharge &&
          fullOption != null &&
          lessonsOption != null &&
          fullOption!.amount != lessonsOption!.amount);

  /// What is shown as picked: the person's answer, else "for the lessons left" (the server's
  /// default) unless an answer is mandatory.
  FirstPeriod? shown(FirstPeriod? picked) =>
      picked ?? (choiceRequired ? null : FirstPeriod.lessons);

  /// What goes with the request; `null` when there is nothing to choose.
  FirstPeriod? toSend(FirstPeriod? picked) => hasChoice ? shown(picked) : null;

  /// The single charge to tell about when there is nothing to choose. Only "by lessons" offered (a
  /// return after the billing start moved) has its own period, not today's.
  JoinPreviewOption get onlyCharge =>
      (fullOption == null ? lessonsOption : null) ??
      JoinPreviewOption(
        periodStart: periodStart,
        periodEnd: periodEnd,
        lessonsLeft: lessonsLeft,
        lessonsTotal: lessonsTotal,
        amount: amount,
      );
}
