import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The groups of the "More" tab, in the order they are shown.
enum MoreSection {
  money,
  people,
  study,
  reports,
  settings;

  String label(AppLocalizations l10n) => switch (this) {
    MoreSection.money => l10n.moreSectionMoney,
    MoreSection.people => l10n.moreSectionPeople,
    MoreSection.study => l10n.moreSectionStudy,
    MoreSection.reports => l10n.moreSectionReports,
    MoreSection.settings => l10n.moreSectionSettings,
  };
}

/// One screen the "More" tab leads to. Who sees it is the rule of its [path]
/// (`canAccessPath`, the web's route rules): one place for the bar, the router and this list.
/// [onlyFor] narrows it further for a screen that other roles open from elsewhere (a mentor's
/// "My tasks" is in the profile, not here).
class MoreEntry {
  const MoreEntry({
    required this.section,
    required this.path,
    required this.icon,
    required this.tone,
    required this.label,
    this.onlyFor,
  });

  final MoreSection section;
  final String path;
  final IconData icon;

  /// The colour of the icon tile, so the eye finds money, people and study apart.
  final AppTone tone;
  final String Function(AppLocalizations l10n) label;
  final Set<Role>? onlyFor;

  /// Whether [role] gets this entry in the list.
  bool shownTo(Role role) =>
      (onlyFor?.contains(role) ?? true) && canAccessPath(role, path);
}
