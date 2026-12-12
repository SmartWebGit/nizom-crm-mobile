import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'monthly_report.freezed.dart';
part 'monthly_report.g.dart';

/// The branch's month in money (`GET /api/Finance/monthly-report`,
/// `nizom-docs/api/finance-monthly-report.md`): the till, tuition and debts, wallets, salaries,
/// forgiven debts and the data checks. The `…Label` captions come in the language of the request.
@Freezed(toJson: false)
abstract class MonthlyReport with _$MonthlyReport {
  const factory MonthlyReport({
    @JsonKey(readValue: _object) required MonthlySummary summary,
    @JsonKey(readValue: _object) required MonthlyCashFlow cashFlow,
    @JsonKey(readValue: _object) required MonthlyTuition tuition,
    @JsonKey(readValue: _object) required MonthlyWallet wallet,
    @JsonKey(readValue: _object) required MonthlyDebtors debtors,

    /// `null` for an Admin: salaries are hidden from them (`api/salary-visibility.md`).
    MonthlyPayroll? payroll,
    @JsonKey(readValue: _object) required MonthlyWrittenOff writtenOff,
    @JsonKey(readValue: _object) required MonthlyReconciliation reconciliation,
    @JsonKey(fromJson: nonEmptyString) String? notice,
  }) = _MonthlyReport;

  factory MonthlyReport.fromJson(Map<String, dynamic> json) =>
      _$MonthlyReportFromJson(json);
}

/// A missing section reads as an empty one, so the screen shows zeros instead of failing.
Object? _object(Map<dynamic, dynamic> json, String key) =>
    jsonObject(json[key]) ?? const <String, dynamic>{};

/// How clean the month's data is (`summary.status`, `reconciliation.status`).
enum MonthlyReportStatus {
  ok,
  warning,
  critical;

  static MonthlyReportStatus fromValue(Object? value) => switch (value) {
    1 => warning,
    2 => critical,
    _ => ok,
  };
}

@Freezed(toJson: false)
abstract class MonthlySummary with _$MonthlySummary {
  const factory MonthlySummary({
    @Default(0) num cashIncome,
    @Default(0) num cashExpense,

    /// `null` for an Admin: without salaries the difference would mislead.
    num? netCashFlow,
    @Default(0) num tuitionDue,
    @Default(0) num tuitionSettled,
    @Default(0) num totalDebt,
    @Default(0) num collectionRate,
    @Default(0) num closingWalletBalance,
  }) = _MonthlySummary;

  factory MonthlySummary.fromJson(Map<String, dynamic> json) =>
      _$MonthlySummaryFromJson(json);
}

@Freezed(toJson: false)
abstract class MonthlyCashFlow with _$MonthlyCashFlow {
  const factory MonthlyCashFlow({
    @JsonKey(readValue: objectList)
    @Default(<MonthlyCashItem>[])
    List<MonthlyCashItem> incomeItems,
    @JsonKey(readValue: objectList)
    @Default(<MonthlyCashItem>[])
    List<MonthlyCashItem> expenseItems,
  }) = _MonthlyCashFlow;

  factory MonthlyCashFlow.fromJson(Map<String, dynamic> json) =>
      _$MonthlyCashFlowFromJson(json);
}

/// One category of the month's income or expenses; a cancellation group comes negative.
@Freezed(toJson: false)
abstract class MonthlyCashItem with _$MonthlyCashItem {
  const factory MonthlyCashItem({
    @JsonKey(defaultValue: '') required String categoryLabel,
    @JsonKey(defaultValue: '') required String sourceTypeLabel,
    @Default(0) num amount,
    @Default(0) int count,
  }) = _MonthlyCashItem;

  factory MonthlyCashItem.fromJson(Map<String, dynamic> json) =>
      _$MonthlyCashItemFromJson(json);
}

@Freezed(toJson: false)
abstract class MonthlyTuition with _$MonthlyTuition {
  const factory MonthlyTuition({
    @Default(0) num currentMonthDebt,
    @Default(0) num oldDebt,
    @Default(0) int paidCyclesCount,
    @Default(0) int unpaidCyclesCount,
  }) = _MonthlyTuition;

  factory MonthlyTuition.fromJson(Map<String, dynamic> json) =>
      _$MonthlyTuitionFromJson(json);
}

@Freezed(toJson: false)
abstract class MonthlyWallet with _$MonthlyWallet {
  const factory MonthlyWallet({
    @Default(0) num topUps,
    @Default(0) num monthlyCharges,
    @Default(0) num withdrawals,
    @Default(0) num adjustments,
    @Default(0) num openingWalletBalance,
    @Default(0) num closingWalletBalance,
  }) = _MonthlyWallet;

  factory MonthlyWallet.fromJson(Map<String, dynamic> json) =>
      _$MonthlyWalletFromJson(json);
}

@Freezed(toJson: false)
abstract class MonthlyDebtors with _$MonthlyDebtors {
  const factory MonthlyDebtors({@Default(0) int debtorsCount}) =
      _MonthlyDebtors;

  factory MonthlyDebtors.fromJson(Map<String, dynamic> json) =>
      _$MonthlyDebtorsFromJson(json);
}

@Freezed(toJson: false)
abstract class MonthlyPayroll with _$MonthlyPayroll {
  const factory MonthlyPayroll({
    @Default(0) num accruedTotal,
    @Default(0) num paidTotal,
    @Default(0) num pendingTotal,
    @Default(0) int recordsCount,
  }) = _MonthlyPayroll;

  factory MonthlyPayroll.fromJson(Map<String, dynamic> json) =>
      _$MonthlyPayrollFromJson(json);
}

@Freezed(toJson: false)
abstract class MonthlyWrittenOff with _$MonthlyWrittenOff {
  const factory MonthlyWrittenOff({
    @Default(0) int count,
    @Default(0) num amount,
  }) = _MonthlyWrittenOff;

  factory MonthlyWrittenOff.fromJson(Map<String, dynamic> json) =>
      _$MonthlyWrittenOffFromJson(json);
}

@Freezed(toJson: false)
abstract class MonthlyReconciliation with _$MonthlyReconciliation {
  const factory MonthlyReconciliation({
    @JsonKey(fromJson: MonthlyReportStatus.fromValue)
    @Default(MonthlyReportStatus.ok)
    MonthlyReportStatus status,
    @JsonKey(readValue: objectList)
    @Default(<MonthlyCheck>[])
    List<MonthlyCheck> checks,
  }) = _MonthlyReconciliation;

  factory MonthlyReconciliation.fromJson(Map<String, dynamic> json) =>
      _$MonthlyReconciliationFromJson(json);
}

/// One data check of the month; only the failing ones are shown.
@Freezed(toJson: false)
abstract class MonthlyCheck with _$MonthlyCheck {
  const factory MonthlyCheck({
    @JsonKey(defaultValue: '') required String keyLabel,

    /// 0 fine, 2 warning, 3 critical.
    @Default(0) int severity,
    @Default(0) int count,
    num? amount,
  }) = _MonthlyCheck;

  const MonthlyCheck._();

  factory MonthlyCheck.fromJson(Map<String, dynamic> json) =>
      _$MonthlyCheckFromJson(json);

  bool get isCritical => severity >= 3;
  bool get failed => severity > 0 && count > 0;
}
