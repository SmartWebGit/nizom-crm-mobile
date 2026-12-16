import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// Whether [role] runs cluster groups (Admin, Manager, SuperAdmin): the cluster screens then show
/// the staff's actions and nothing is locked as "somebody else's group".
bool isClusterStaff(Role? role) => can(role, AppAction.clusterGroupsEdit);
