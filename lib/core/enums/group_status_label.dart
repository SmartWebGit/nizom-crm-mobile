import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Text and badge color of a group status. A new status is added here and nowhere else.
extension GroupStatusLabel on GroupStatus {
  String label(AppLocalizations l10n) => switch (this) {
    GroupStatus.active => l10n.groupStatusActive,
    GroupStatus.inactive => l10n.groupStatusInactive,
    GroupStatus.completed => l10n.groupStatusCompleted,
  };

  /// The same words said about a group: in Russian a group is "she".
  String groupLabel(AppLocalizations l10n) => switch (this) {
    GroupStatus.active => l10n.groupBadgeActive,
    GroupStatus.inactive => l10n.groupBadgeInactive,
    GroupStatus.completed => l10n.groupBadgeCompleted,
  };

  StatusTone get tone => switch (this) {
    GroupStatus.active => StatusTone.success,
    GroupStatus.inactive => StatusTone.error,
    GroupStatus.completed => StatusTone.info,
  };
}
