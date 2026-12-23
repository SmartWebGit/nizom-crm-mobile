import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';

/// Whether [role] may read the change history (Manager and SuperAdmin, `settings:audit:view`).
bool canViewAuditHistory(Role? role) => can(role, AppAction.auditView);

/// The "History" item of a card's "⋯" menu, for [value] of that menu's own actions. Reading is not
/// a change, so it stays in the menu while the subscription is paused; the caller shows it only
/// when [canViewAuditHistory]. [label]: another name, for a card that already has a "History" of its
/// own.
AppMenuItem<T> auditHistoryMenuItem<T>(
  AppLocalizations l10n,
  T value, {
  String? label,
}) => AppMenuItem(
  value: value,
  label: label ?? l10n.auditHistoryAction,
  icon: LucideIcons.history,
);
