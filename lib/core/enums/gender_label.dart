import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Localized label of [Gender].
extension GenderLabel on Gender {
  String label(AppLocalizations l10n) => switch (this) {
    Gender.male => l10n.genderMale,
    Gender.female => l10n.genderFemale,
  };
}
