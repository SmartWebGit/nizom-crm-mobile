// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monthly_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MonthlyReport _$MonthlyReportFromJson(Map<String, dynamic> json) =>
    _MonthlyReport(
      summary: MonthlySummary.fromJson(
        _object(json, 'summary') as Map<String, dynamic>,
      ),
      cashFlow: MonthlyCashFlow.fromJson(
        _object(json, 'cashFlow') as Map<String, dynamic>,
      ),
      tuition: MonthlyTuition.fromJson(
        _object(json, 'tuition') as Map<String, dynamic>,
      ),
      wallet: MonthlyWallet.fromJson(
        _object(json, 'wallet') as Map<String, dynamic>,
      ),
      debtors: MonthlyDebtors.fromJson(
        _object(json, 'debtors') as Map<String, dynamic>,
      ),
      payroll: json['payroll'] == null
          ? null
          : MonthlyPayroll.fromJson(json['payroll'] as Map<String, dynamic>),
      writtenOff: MonthlyWrittenOff.fromJson(
        _object(json, 'writtenOff') as Map<String, dynamic>,
      ),
      reconciliation: MonthlyReconciliation.fromJson(
        _object(json, 'reconciliation') as Map<String, dynamic>,
      ),
      notice: nonEmptyString(json['notice']),
    );

_MonthlySummary _$MonthlySummaryFromJson(Map<String, dynamic> json) =>
    _MonthlySummary(
      cashIncome: json['cashIncome'] as num? ?? 0,
      cashExpense: json['cashExpense'] as num? ?? 0,
      netCashFlow: json['netCashFlow'] as num?,
      tuitionDue: json['tuitionDue'] as num? ?? 0,
      tuitionSettled: json['tuitionSettled'] as num? ?? 0,
      totalDebt: json['totalDebt'] as num? ?? 0,
      collectionRate: json['collectionRate'] as num? ?? 0,
      closingWalletBalance: json['closingWalletBalance'] as num? ?? 0,
    );

_MonthlyCashFlow _$MonthlyCashFlowFromJson(Map<String, dynamic> json) =>
    _MonthlyCashFlow(
      incomeItems:
          (objectList(json, 'incomeItems') as List<dynamic>?)
              ?.map((e) => MonthlyCashItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MonthlyCashItem>[],
      expenseItems:
          (objectList(json, 'expenseItems') as List<dynamic>?)
              ?.map((e) => MonthlyCashItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MonthlyCashItem>[],
    );

_MonthlyCashItem _$MonthlyCashItemFromJson(Map<String, dynamic> json) =>
    _MonthlyCashItem(
      categoryLabel: json['categoryLabel'] as String? ?? '',
      sourceTypeLabel: json['sourceTypeLabel'] as String? ?? '',
      amount: json['amount'] as num? ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );

_MonthlyTuition _$MonthlyTuitionFromJson(Map<String, dynamic> json) =>
    _MonthlyTuition(
      currentMonthDebt: json['currentMonthDebt'] as num? ?? 0,
      oldDebt: json['oldDebt'] as num? ?? 0,
      paidCyclesCount: (json['paidCyclesCount'] as num?)?.toInt() ?? 0,
      unpaidCyclesCount: (json['unpaidCyclesCount'] as num?)?.toInt() ?? 0,
    );

_MonthlyWallet _$MonthlyWalletFromJson(Map<String, dynamic> json) =>
    _MonthlyWallet(
      topUps: json['topUps'] as num? ?? 0,
      monthlyCharges: json['monthlyCharges'] as num? ?? 0,
      withdrawals: json['withdrawals'] as num? ?? 0,
      adjustments: json['adjustments'] as num? ?? 0,
      openingWalletBalance: json['openingWalletBalance'] as num? ?? 0,
      closingWalletBalance: json['closingWalletBalance'] as num? ?? 0,
    );

_MonthlyDebtors _$MonthlyDebtorsFromJson(Map<String, dynamic> json) =>
    _MonthlyDebtors(debtorsCount: (json['debtorsCount'] as num?)?.toInt() ?? 0);

_MonthlyPayroll _$MonthlyPayrollFromJson(Map<String, dynamic> json) =>
    _MonthlyPayroll(
      accruedTotal: json['accruedTotal'] as num? ?? 0,
      paidTotal: json['paidTotal'] as num? ?? 0,
      pendingTotal: json['pendingTotal'] as num? ?? 0,
      recordsCount: (json['recordsCount'] as num?)?.toInt() ?? 0,
    );

_MonthlyWrittenOff _$MonthlyWrittenOffFromJson(Map<String, dynamic> json) =>
    _MonthlyWrittenOff(
      count: (json['count'] as num?)?.toInt() ?? 0,
      amount: json['amount'] as num? ?? 0,
    );

_MonthlyReconciliation _$MonthlyReconciliationFromJson(
  Map<String, dynamic> json,
) => _MonthlyReconciliation(
  status: json['status'] == null
      ? MonthlyReportStatus.ok
      : MonthlyReportStatus.fromValue(json['status']),
  checks:
      (objectList(json, 'checks') as List<dynamic>?)
          ?.map((e) => MonthlyCheck.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <MonthlyCheck>[],
);

_MonthlyCheck _$MonthlyCheckFromJson(Map<String, dynamic> json) =>
    _MonthlyCheck(
      keyLabel: json['keyLabel'] as String? ?? '',
      severity: (json['severity'] as num?)?.toInt() ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
      amount: json['amount'] as num?,
    );
