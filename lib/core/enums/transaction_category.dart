/// What a manual income or expense of the branch is for; values match the backend's
/// `TransactionCategory` (`nizom-docs/api/transactions.md`, `finance-daily-report.md`).
enum TransactionCategory {
  studentPayment(1),
  grant(2),
  donorFunding(3),
  serviceIncome(4),
  discountAdjustment(5),
  otherIncome(99),
  mentorSalary(100),
  employeeSalary(101),
  rent(102),
  utilities(103),
  educationalMaterials(104),
  marketing(105),
  maintenance(106),
  transport(107),
  salaryAdvance(108),
  otherExpense(199);

  const TransactionCategory(this.value);

  final int value;

  /// What a person may pick for a new income (the web's `getTransactionIncomeTypeOptions`).
  static const List<TransactionCategory> manualIncome = [
    grant,
    donorFunding,
    serviceIncome,
    otherIncome,
  ];

  /// What a person may pick for a new expense; salaries go through the salary module, not here.
  static const List<TransactionCategory> manualExpense = [
    rent,
    utilities,
    educationalMaterials,
    marketing,
    maintenance,
    transport,
    otherExpense,
  ];

  /// `null` for a missing or unknown value.
  static TransactionCategory? fromValue(Object? value) {
    for (final category in values) {
      if (category.value == value) return category;
    }
    return null;
  }
}
