import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// What a manual income or expense is for, in words. A new category is added here and nowhere else.
extension TransactionCategoryLabel on TransactionCategory {
  String label(AppLocalizations l10n) => switch (this) {
    TransactionCategory.studentPayment => l10n.txCategoryStudentPayment,
    TransactionCategory.grant => l10n.txCategoryGrant,
    TransactionCategory.donorFunding => l10n.txCategoryDonorFunding,
    TransactionCategory.serviceIncome => l10n.txCategoryServiceIncome,
    TransactionCategory.discountAdjustment => l10n.txCategoryDiscountAdjustment,
    TransactionCategory.otherIncome => l10n.txCategoryOtherIncome,
    TransactionCategory.mentorSalary => l10n.txCategoryMentorSalary,
    TransactionCategory.employeeSalary => l10n.txCategoryEmployeeSalary,
    TransactionCategory.rent => l10n.txCategoryRent,
    TransactionCategory.utilities => l10n.txCategoryUtilities,
    TransactionCategory.educationalMaterials =>
      l10n.txCategoryEducationalMaterials,
    TransactionCategory.marketing => l10n.txCategoryMarketing,
    TransactionCategory.maintenance => l10n.txCategoryMaintenance,
    TransactionCategory.transport => l10n.txCategoryTransport,
    TransactionCategory.salaryAdvance => l10n.txCategorySalaryAdvance,
    TransactionCategory.otherExpense => l10n.txCategoryOtherExpense,
  };
}
