/// Which way money goes in the branch's reports and manual transactions; values match the
/// backend's `CashFlowType` / `TransactionType` (`nizom-docs/api/finance-daily-report.md`).
enum CashFlowType {
  income(1),
  expense(2);

  const CashFlowType(this.value);

  final int value;
}
