import 'package:nizom_crm_mobile/core/enums/guardian_relation.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Localized label of [GuardianRelation].
extension GuardianRelationLabel on GuardianRelation {
  String label(AppLocalizations l10n) => switch (this) {
    GuardianRelation.father => l10n.guardianFather,
    GuardianRelation.mother => l10n.guardianMother,
    GuardianRelation.grandfather => l10n.guardianGrandfather,
    GuardianRelation.grandmother => l10n.guardianGrandmother,
    GuardianRelation.brother => l10n.guardianBrother,
    GuardianRelation.sister => l10n.guardianSister,
    GuardianRelation.uncle => l10n.guardianUncle,
    GuardianRelation.aunt => l10n.guardianAunt,
    GuardianRelation.other => l10n.guardianOther,
  };
}
