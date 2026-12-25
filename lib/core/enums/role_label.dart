import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Role names for the UI. The one place that maps a [Role] to text; a new role is added here.
extension RoleLabel on Role {
  String label(AppLocalizations l10n) => switch (this) {
    Role.superAdmin => l10n.roleSuperAdmin,
    Role.admin => l10n.roleAdmin,
    Role.manager => l10n.roleManager,
    Role.mentor => l10n.roleMentor,
    Role.student => l10n.roleStudent,
    Role.parent => l10n.roleParent,
    Role.user => l10n.roleUser,
  };
}
