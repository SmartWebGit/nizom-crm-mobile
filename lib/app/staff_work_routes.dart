import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/activity/presentation/screens/activity_screen.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/screens/complaints_screen.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/screens/task_screen.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/screens/tasks_screen.dart';

/// The staff's screens about the work of the branch that only the mobile app has (the web has no
/// tasks screen and no feed): the tasks with their cards, the feed of events and the clients' complaints. Each covers the
/// whole app and comes back with "‹"; who may open one is the rule of its path.
List<RouteBase> staffWorkRoutes(GlobalKey<NavigatorState> root) => [
  GoRoute(
    path: AppRoutes.activity,
    parentNavigatorKey: root,
    builder: (_, _) => const ActivityScreen(),
  ),
  GoRoute(
    path: AppRoutes.complaints,
    parentNavigatorKey: root,
    builder: (_, _) => const ComplaintsScreen(),
  ),
  GoRoute(
    path: AppRoutes.tasks,
    parentNavigatorKey: root,
    builder: (_, _) => const TasksScreen(),
    routes: [
      GoRoute(
        path: ':id',
        parentNavigatorKey: root,
        builder: (_, state) => TaskScreen(
          taskId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  ),
];
