import 'package:nizom_crm_mobile/core/enums/group_status.dart';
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

  /// The words said to a student of the group: a group not started yet is not "inactive" for
  /// them, it starts soon.
  String memberLabel(AppLocalizations l10n) => this == GroupStatus.inactive
      ? l10n.groupBadgeNotStarted
      : groupLabel(l10n);

  /// The badge color for a student: a group that starts soon is news, not a problem.
  StatusTone get memberTone =>
      this == GroupStatus.inactive ? StatusTone.info : tone;

  StatusTone get tone => switch (this) {
    GroupStatus.active => StatusTone.success,
    GroupStatus.inactive => StatusTone.error,
    GroupStatus.completed => StatusTone.info,
  };
}
