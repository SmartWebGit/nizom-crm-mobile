import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The part of the day in words. A new one is added here only.
extension PreferredTimeLabel on PreferredTime {
  String label(AppLocalizations l10n) => switch (this) {
    PreferredTime.morning => l10n.preferredTimeMorning,
    PreferredTime.afternoon => l10n.preferredTimeAfternoon,
    PreferredTime.evening => l10n.preferredTimeEvening,
  };
}
