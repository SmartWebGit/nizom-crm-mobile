import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/screens/candidates_screen.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/screens/debtors_screen.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/screens/upcoming_payments_screen.dart';

/// The branch's screens the staff open from their home and from "More". Each covers the whole app,
/// tab bar included ([root] is the app's root navigator), and comes back with "‹". Who may open one
/// is the rule of its path (`canAccessPath`), checked by the router.
List<RouteBase> staffScreenRoutes(GlobalKey<NavigatorState> root) => [
  GoRoute(
    path: AppRoutes.debtors,
    parentNavigatorKey: root,
    builder: (_, _) => const DebtorsScreen(),
  ),
  GoRoute(
    path: AppRoutes.upcomingPayments,
    parentNavigatorKey: root,
    builder: (_, _) => const UpcomingPaymentsScreen(),
  ),
  GoRoute(
    path: AppRoutes.candidates,
    parentNavigatorKey: root,
    builder: (_, _) => const CandidatesScreen(),
  ),
];
