import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app/app_shell.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/router/splash_done.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/screens/language_choice_screen.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/screens/candidates_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_group_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_groups_screen.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/screens/debtors_screen.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/screens/upcoming_payments_screen.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/group_detail_screen.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/group_student_screen.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/groups_screen.dart';
import 'package:nizom_crm_mobile/features/home/presentation/screens/home_screen.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/screens/group_journal_screen.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/mentor_salary_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/mentor_schedule_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/payslip_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:nizom_crm_mobile/features/splash/presentation/screens/splash_screen.dart';
import 'package:nizom_crm_mobile/features/student/presentation/screens/student_comments_screen.dart';
import 'package:nizom_crm_mobile/features/student/presentation/screens/student_schedule_screen.dart';
import 'package:nizom_crm_mobile/features/student/presentation/screens/student_wallet_screen.dart';
import 'package:nizom_crm_mobile/features/student/presentation/screens/wallet_history_screen.dart';
import 'package:nizom_crm_mobile/features/students/presentation/screens/my_students_screen.dart';
import 'package:nizom_crm_mobile/features/students/presentation/screens/staff_student_screen.dart';
import 'package:nizom_crm_mobile/features/students/presentation/screens/students_screen.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/screens/ui_kit_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_pages.dart';

/// The app's router. It reacts to the auth state: no session -> login (on a phone where the language
/// was never picked, the language choice first), session -> app, and a route the role may not
/// open -> home. Screens never navigate after login/logout; this does it.
/// Screens opened with `parentNavigatorKey: _rootNavigatorKey` cover the whole app, tab bar included.
final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.listen(splashDoneProvider, (_, _) => refresh.value++);
  ref.listen(languageChosenProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final splashDone = ref.read(splashDoneProvider);
      final location = state.uri.path;

      // The splash stays until the session is known and the logo has played.
      if (!splashDone || (auth.isLoading && !auth.hasValue)) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final session = auth.value;
      if (session == null) {
        // The language comes first: everything after it is in that language.
        if (!ref.read(languageChosenProvider)) {
          return location == AppRoutes.language ? null : AppRoutes.language;
        }
        return AppRoutes.anonymous.contains(location) ? null : AppRoutes.login;
      }

      if (AppRoutes.anonymous.contains(location) ||
          location == AppRoutes.splash ||
          location == AppRoutes.language) {
        return AppRoutes.home;
      }
      if (!canAccessPath(session.user.role, location)) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.language,
        builder: (_, _) => const LanguageChoiceScreen(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, state) => ForgotPasswordScreen(
          initialUsername: state.uri.queryParameters['username'] ?? '',
        ),
      ),
      // One branch per section of the bar, each with its own navigator: a section keeps its
      // scroll, filters and open screens while the person is in another one.
      StatefulShellRoute(
        builder: (context, state, shell) =>
            AppShell(location: state.uri.path, shell: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            SectionPages(currentIndex: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.groups,
                builder: (_, _) => const GroupsScreen(),
                // The group and its journal stay inside the shell: the bottom bar is on them too.
                routes: [
                  // Before `:id`, which would take "students" for a group id.
                  GoRoute(
                    path: 'students',
                    builder: (_, _) => const MyStudentsScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => GroupDetailScreen(
                      groupId:
                          int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                    ),
                    routes: [
                      // Not in `routeRoles` (generated from the web): the screen checks the role.
                      GoRoute(
                        path: 'students/:studentId',
                        builder: (_, state) => GroupStudentScreen(
                          groupId:
                              int.tryParse(state.pathParameters['id'] ?? '') ??
                              0,
                          studentId:
                              int.tryParse(
                                state.pathParameters['studentId'] ?? '',
                              ) ??
                              0,
                        ),
                      ),
                      GoRoute(
                        path: 'journal',
                        builder: (_, state) => GroupJournalScreen(
                          groupId:
                              int.tryParse(state.pathParameters['id'] ?? '') ??
                              0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.studentSchedule,
                builder: (_, _) => const StudentScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.clusterGroups,
                builder: (_, _) => const ClusterGroupsScreen(),
                // A subject of the cluster is an ordinary group: it opens as `/groups/:id`, pushed
                // here, so the bar stays on this section.
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => ClusterGroupScreen(
                      clusterGroupId:
                          int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.mySalary,
                builder: (_, _) => const MentorSalaryScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, state) => PayslipScreen(
                      recordId:
                          int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.students,
                builder: (_, _) => const StudentsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, state) => StaffStudentScreen(
                      studentId:
                          int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                    ),
                    routes: [
                      GoRoute(
                        path: 'wallet',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (_, state) => WalletHistoryScreen(
                          studentId:
                              int.tryParse(state.pathParameters['id'] ?? '') ??
                              0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'wallet',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, _) => const StudentWalletScreen(),
                    routes: [
                      GoRoute(
                        path: 'history',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (_, _) => const WalletHistoryScreen(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'comments',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, _) => const StudentCommentsScreen(),
                  ),
                  GoRoute(
                    path: 'schedule',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, _) => const MentorScheduleScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.notifications,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.debtors,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const DebtorsScreen(),
      ),
      GoRoute(
        path: AppRoutes.upcomingPayments,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const UpcomingPaymentsScreen(),
      ),
      GoRoute(
        path: AppRoutes.candidates,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const CandidatesScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.uiKit,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, _) => const UiKitScreen(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
