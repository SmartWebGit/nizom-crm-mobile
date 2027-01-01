import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_group_screen.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/group_detail_screen.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/group_student_screen.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/screens/group_journal_screen.dart';

int _id(GoRouterState state, [String name = 'id']) =>
    int.tryParse(state.pathParameters[name] ?? '') ?? 0;

/// A group (`:id`) with one of its students and its journal. Stands in the router twice: in the
/// frame with the bottom bar and, with [root], over it ([overBarRoutes]).
GoRoute groupRoute({
  String path = ':id',
  GlobalKey<NavigatorState>? root,
}) => GoRoute(
  path: path,
  parentNavigatorKey: root,
  builder: (_, state) => GroupDetailScreen(groupId: _id(state)),
  routes: [
    // Not in `routeRoles` (generated from the web): the screen checks the role.
    GoRoute(
      path: 'students/:studentId',
      parentNavigatorKey: root,
      builder: (_, state) => GroupStudentScreen(
        groupId: _id(state),
        studentId: _id(state, 'studentId'),
      ),
    ),
    GoRoute(
      path: 'journal',
      parentNavigatorKey: root,
      builder: (_, state) => GroupJournalScreen(
        groupId: _id(state),
        initialLessonId: int.tryParse(
          state.uri.queryParameters['lessonId'] ?? '',
        ),
        initialDate: parseDay(state.uri.queryParameters['date']),
      ),
    ),
  ],
);

/// The mentor's cluster group (`:id`). A subject of the cluster is an ordinary group: it opens as
/// `/groups/:id`, pushed over this screen, so the bar stays on this section.
GoRoute clusterGroupRoute({
  String path = ':id',
  GlobalKey<NavigatorState>? root,
}) => GoRoute(
  path: path,
  parentNavigatorKey: root,
  builder: (_, state) => ClusterGroupScreen(clusterGroupId: _id(state)),
);

/// The same two screens for a covering screen that opens them (`overBarPath`): without the bar, and
/// "back" returns to where they were opened from.
List<RouteBase> overBarRoutes(GlobalKey<NavigatorState> root) => [
  groupRoute(path: '${AppRoutes.overBar}${AppRoutes.groups}/:id', root: root),
  clusterGroupRoute(
    path: '${AppRoutes.overBar}${AppRoutes.clusterGroups}/:id',
    root: root,
  ),
];
