import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Who the guardian is to the student, from the backend's relation name (`Mother`, `Father`,
/// ...); anything else is "Other".
String guardianRelationLabel(AppLocalizations l10n, String relation) {
  return switch (relation.toLowerCase()) {
    'father' => l10n.guardianFather,
    'mother' => l10n.guardianMother,
    'grandfather' => l10n.guardianGrandfather,
    'grandmother' => l10n.guardianGrandmother,
    'brother' => l10n.guardianBrother,
    'sister' => l10n.guardianSister,
    'uncle' => l10n.guardianUncle,
    'aunt' => l10n.guardianAunt,
    _ => l10n.guardianOther,
  };
}
