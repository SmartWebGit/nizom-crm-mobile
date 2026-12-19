import 'package:nizom_crm_mobile/core/enums/task_category.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Text of a task's category.
extension TaskCategoryLabel on TaskCategory {
  String label(AppLocalizations l10n) => switch (this) {
    TaskCategory.finance => l10n.tasksCategoryFinance,
    TaskCategory.sales => l10n.tasksCategorySales,
    TaskCategory.journal => l10n.tasksCategoryJournal,
    TaskCategory.teachers => l10n.tasksCategoryTeachers,
    TaskCategory.documentation => l10n.tasksCategoryDocumentation,
    TaskCategory.marketing => l10n.tasksCategoryMarketing,
    TaskCategory.technical => l10n.tasksCategoryTechnical,
    TaskCategory.operations => l10n.tasksCategoryOperations,
    TaskCategory.other => l10n.tasksCategoryOther,
  };
}
