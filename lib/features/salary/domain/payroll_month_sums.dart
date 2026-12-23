import 'package:freezed_annotation/freezed_annotation.dart';

part 'payroll_month_sums.freezed.dart';
part 'payroll_month_sums.g.dart';

/// The money of a month by what it is made of (`statistics` of `GET /api/Payroll/records/paginated`):
/// the closing screen counts people and steps, not bonuses and fines.
@Freezed(toJson: false)
abstract class PayrollMonthSums with _$PayrollMonthSums {
  const factory PayrollMonthSums({
    @JsonKey(name: 'totalGrossAmount') @Default(0) num gross,
    @JsonKey(name: 'totalBonusAmount') @Default(0) num bonuses,
    @JsonKey(name: 'totalFineAmount') @Default(0) num fines,
    @JsonKey(name: 'totalAdvanceDeduction') @Default(0) num advances,
    @JsonKey(name: 'totalNetAmount') @Default(0) num net,
    @JsonKey(name: 'totalRoundedNetAmount') num? roundedNet,
  }) = _PayrollMonthSums;

  factory PayrollMonthSums.fromJson(Map<String, dynamic> json) =>
      _$PayrollMonthSumsFromJson(json);
}
