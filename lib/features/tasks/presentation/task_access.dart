import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// Whether [role] reviews tasks (SuperAdmin, Admin, Manager, `nizom-docs/api/tasks.md`): sets them,
/// changes them, accepts or sends them back, cancels and deletes. The web has no tasks screen, so
/// the rule lives here and not in the generated actions.
bool isTaskReviewer(Role? role) =>
    role == Role.superAdmin || role == Role.admin || role == Role.manager;
