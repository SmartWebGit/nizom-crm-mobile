/// The parts of the cash control; the summary opens the others from its counters and cashiers.
enum CashTab {
  summary,
  operations,
  corrections,
  sms,
  phones,
  attending,
  anomalies,
  expenses;

  /// Tabs whose rows can be narrowed to one cashier (the web does the same).
  bool get hasCashierFilter =>
      this == operations || this == corrections || this == expenses;

  /// Tabs that give their rows as an Excel file; the summary and the phones have none.
  bool get canExport => this != summary && this != phones;
}
