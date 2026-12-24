import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'cash_flow_totals.freezed.dart';
part 'cash_flow_totals.g.dart';

/// The sums over a whole period or day of the income or expenses report, not of one page
/// (`data` of `GET /api/Transaction/report` and `daily-report`): cancellations already taken off.
@Freezed(toJson: false)
abstract class CashFlowTotals with _$CashFlowTotals {
  const factory CashFlowTotals({
    /// The period the server applied: shown on the filter (`report` only).
    @JsonKey(fromJson: parseDate) DateTime? from,
    @JsonKey(fromJson: parseDate) DateTime? to,

    /// Net of cancellations: may be below zero.
    @Default(0) num totalAmount,
    @Default(0) num cashAmount,
    @Default(0) num onlineAmount,
    @Default(0) num unknownMethodAmount,
    @Default(0) int count,

    /// How much was cancelled, without a sign; already taken off [totalAmount].
    @Default(0) num reversedAmount,
    @Default(0) int reversalCount,
    @JsonKey(readValue: objectList)
    @Default(<CashFlowShare>[])
    List<CashFlowShare> categoryBreakdown,

    /// Debts forgiven in the period (`daily-report` only): not money, shown apart.
    @Default(0) num writtenOffAmount,

    /// An Admin sees no salaries: the server says so in its own words (`api/salary-visibility.md`).
    @JsonKey(fromJson: nonEmptyString) String? notice,

    /// The sums are without the salaries; [expenseTitle] is the name they then go by.
    @Default(false) bool salaryExcluded,
    @JsonKey(fromJson: nonEmptyString) String? expenseTitle,
  }) = _CashFlowTotals;

  factory CashFlowTotals.fromJson(Map<String, dynamic> json) =>
      _$CashFlowTotalsFromJson(json);
}

/// One kind of lines in the totals (`categoryBreakdown[]`): its caption from the server, in the
/// language of the request, its signed sum and how many lines.
@Freezed(toJson: false)
abstract class CashFlowShare with _$CashFlowShare {
  const factory CashFlowShare({
    @JsonKey(defaultValue: '') required String categoryName,
    @Default(0) num amount,
    @Default(0) int count,
  }) = _CashFlowShare;

  factory CashFlowShare.fromJson(Map<String, dynamic> json) =>
      _$CashFlowShareFromJson(json);
}
