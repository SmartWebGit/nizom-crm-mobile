import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'payroll_contract.freezed.dart';
part 'payroll_contract.g.dart';

/// One line of a contract: a kind of pay and its rate.
@Freezed(toJson: false)
abstract class PayrollComponent with _$PayrollComponent {
  const PayrollComponent._();

  const factory PayrollComponent({
    required PayrollComponentKind kind,
    required double rate,

    /// Only a salary: pay by the days worked and not the full amount.
    @Default(false) bool fixedByWorkedDays,
  }) = _PayrollComponent;

  Map<String, Object> toJson() => {
    'kind': kind.value,
    'rate': rate,
    if (kind.hasWorkedDaysMode) 'fixedByWorkedDays': fixedByWorkedDays,
  };
}

/// One version of a person's pay terms (`nizom-docs/api/payroll-contracts.md`, §5): the period it
/// holds and what it pays. A new version closes the one before it.
@Freezed(toJson: false)
abstract class PayrollContract with _$PayrollContract {
  const PayrollContract._();

  const factory PayrollContract({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(fromJson: parseDate) DateTime? effectiveFrom,

    /// `null`: no end.
    @JsonKey(fromJson: parseDate) DateTime? effectiveTo,
    @JsonKey(defaultValue: false) required bool isCurrent,

    /// Paid or approved months lie in its period: it can no longer be changed or deleted.
    @JsonKey(defaultValue: false) required bool isLocked,
    @JsonKey(fromJson: _readComponents)
    required List<PayrollComponent> components,
    String? description,
  }) = _PayrollContract;

  factory PayrollContract.fromJson(Map<String, dynamic> json) =>
      _$PayrollContractFromJson(json);

  /// The last day of this version when a new one starts on [day]: the server closes it the day
  /// before. `null` when [day] is outside of it, so nothing is cut.
  DateTime? endsWhenReplacedOn(DateTime day) {
    final from = effectiveFrom;
    final to = effectiveTo;
    if (from == null || !from.isBefore(day)) return null;
    if (to != null && to.isBefore(day)) return null;
    return DateTime(day.year, day.month, day.day - 1);
  }
}

/// All versions of one person.
extension PayrollContractVersions on List<PayrollContract> {
  /// The version in force today.
  PayrollContract? get current =>
      where((version) => version.isCurrent).firstOrNull;

  /// The last day a version that starts on [from] may hold: the one before the next version starts;
  /// `null` when nothing comes after it.
  DateTime? lastFreeDay(DateTime from) {
    DateTime? next;
    for (final PayrollContract(:effectiveFrom) in this) {
      if (effectiveFrom == null || !effectiveFrom.isAfter(from)) continue;
      if (next == null || effectiveFrom.isBefore(next)) next = effectiveFrom;
    }
    return next == null ? null : DateTime(next.year, next.month, next.day - 1);
  }
}

List<PayrollComponent> _readComponents(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map<String, dynamic>)
        if (PayrollComponentKind.fromValue(item['kind']) case final kind?)
          PayrollComponent(
            kind: kind,
            rate: looseNum(item['rate'])?.toDouble() ?? 0,
            fixedByWorkedDays: item['fixedByWorkedDays'] == true,
          ),
  ];
}
