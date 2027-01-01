import 'package:flutter/widgets.dart' show IconData;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/more/presentation/more_entries.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// A screen the search opens by its name.
class SearchPage {
  const SearchPage({
    required this.path,
    required this.icon,
    required this.tone,
    required this.label,
    required this.inBar,
  });

  final String path;
  final IconData icon;
  final AppTone tone;
  final String Function(AppLocalizations l10n) label;

  /// A section of the bottom bar: the app goes to it, any other screen opens on top.
  final bool inBar;
}

/// Sub-screens merged out of "More" to cut duplication but kept directly searchable here.
final List<SearchPage> _extraSearchPages = [
  SearchPage(
    path: AppRoutes.financeExpenses,
    icon: LucideIcons.arrowUpFromLine,
    tone: AppTone.error,
    label: (l10n) => l10n.financeExpensesTitle,
    inBar: false,
  ),
  SearchPage(
    path: AppRoutes.reportsAnalytics,
    icon: LucideIcons.chartLine,
    tone: AppTone.success,
    label: (l10n) => l10n.reportsAnalyticsTitle,
    inBar: false,
  ),
  SearchPage(
    path: AppRoutes.reportsAttention,
    icon: LucideIcons.triangleAlert,
    tone: AppTone.warning,
    label: (l10n) => l10n.reportsAttentionTitle,
    inBar: false,
  ),
];

/// Every screen [role] may open: the sections of the bar, then the lines of "More" (which is a
/// list of these very screens, so it is not one of them), plus searchable sub-screens.
List<SearchPage> searchPages(Role role) => [
  for (final module in visibleModules(role))
    if (module.path != AppRoutes.more)
      SearchPage(
        path: module.path,
        icon: module.icon,
        tone: AppTone.info,
        label: module.label,
        inBar: true,
      ),
  for (final entry in moreEntries)
    if (entry.shownTo(role))
      SearchPage(
        path: entry.path,
        icon: entry.icon,
        tone: entry.tone,
        label: entry.label,
        inBar: false,
      ),
  for (final extra in _extraSearchPages)
    if (canAccessPath(role, extra.path)) extra,
];
