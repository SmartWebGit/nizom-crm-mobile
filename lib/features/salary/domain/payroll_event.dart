import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';

part 'payroll_event.freezed.dart';
part 'payroll_event.g.dart';

/// What was done with a record (`PayrollEventKind`, `nizom-docs/api/payroll-corrections.md` §8).
enum PayrollEventKind {
  calculated(0),
  approved(1),
  unapproved(2),
  paid(3),
  adjustmentAdded(4),
  adjustmentChanged(5),
  adjustmentDeleted(6),
  debtCarried(7);

  const PayrollEventKind(this.value);

  final int value;

  static PayrollEventKind? fromValue(Object? value) {
    for (final kind in values) {
      if (kind.value == value) return kind;
    }
    return null;
  }
}

/// Unknown kinds are dropped by the record (`payroll_record.dart`), so the fallback is never seen.
PayrollEventKind _kind(Object? value) =>
    PayrollEventKind.fromValue(value) ?? PayrollEventKind.calculated;

/// A step of a record's life (`events`): what, by whom and when, and why. The server's ready `text`
/// is Russian only, so the screen writes its own from these fields.
@Freezed(toJson: false)
abstract class PayrollEvent with _$PayrollEvent {
  const factory PayrollEvent({
    @JsonKey(fromJson: _kind) required PayrollEventKind kind,

    /// What was added, changed or deleted.
    @JsonKey(fromJson: PayrollAdjustmentType.fromValue)
    PayrollAdjustmentType? adjustmentType,
    num? amount,

    /// The sum before a change; for a new line correction what the server had counted.
    num? previousAmount,
    @JsonKey(fromJson: nonEmptyString) String? reason,
    @JsonKey(fromJson: nonEmptyString) String? userName,
    @JsonKey(fromJson: parseDate) DateTime? at,
  }) = _PayrollEvent;

  factory PayrollEvent.fromJson(Map<String, dynamic> json) =>
      _$PayrollEventFromJson(json);
}
