import 'package:nizom_crm_mobile/features/parent/domain/parent_child.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// UI labels for [ParentRelation].
extension ParentRelationLabel on ParentRelation {
  String label(AppLocalizations l10n) => switch (this) {
    ParentRelation.father => l10n.parentRelationFather,
    ParentRelation.mother => l10n.parentRelationMother,
    ParentRelation.grandfather => l10n.parentRelationGrandfather,
    ParentRelation.grandmother => l10n.parentRelationGrandmother,
    ParentRelation.brother => l10n.parentRelationBrother,
    ParentRelation.sister => l10n.parentRelationSister,
    ParentRelation.uncle => l10n.parentRelationUncle,
    ParentRelation.aunt => l10n.parentRelationAunt,
    ParentRelation.other => l10n.parentRelationOther,
  };
}
