import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// Where a link to the web's `/cluster-groups*` takes the staff, or `null` when it stays as it is.
///
/// `/cluster-groups` is a tab of the mentor's bottom bar; the staff have no such tab, so their
/// cluster groups live on screens of their own (`/cohorts*`), and a subgroup's journal is the
/// group's journal (`/groups/{id}/journal`). A notification or an old link still opens the right
/// screen.
String? staffClusterPath(Role role, String location) {
  if (!can(role, AppAction.clusterGroupsEdit)) return null;
  final uri = Uri.parse(location);
  final segments = uri.pathSegments;
  if (segments.isEmpty || '/${segments.first}' != AppRoutes.clusterGroups) {
    return null;
  }
  return switch (segments.skip(1).toList()) {
    [] => AppRoutes.cohorts,
    ['create'] => AppRoutes.cohortCreate,
    [final id] => AppRoutes.cohort(int.tryParse(id) ?? 0),
    [_, 'subgroups', final subgroupId, 'journal'] => AppRoutes.groupJournal(
      int.tryParse(subgroupId) ?? 0,
    ),
    _ => AppRoutes.cohorts,
  };
}
