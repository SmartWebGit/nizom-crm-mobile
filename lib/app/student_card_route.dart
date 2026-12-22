import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/student_sms_screen.dart';
import 'package:nizom_crm_mobile/features/student/presentation/screens/wallet_history_screen.dart';
import 'package:nizom_crm_mobile/features/students/presentation/screens/staff_student_screen.dart';

/// A student's card for the branch's staff (`/students/:id`) with its own screens: every wallet
/// operation and every SMS. Each covers the whole app and comes back with "‹".
GoRoute studentCardRoute(GlobalKey<NavigatorState> root) {
  int id(GoRouterState state) =>
      int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
  return GoRoute(
    path: ':id',
    parentNavigatorKey: root,
    builder: (_, state) => StaffStudentScreen(studentId: id(state)),
    routes: [
      GoRoute(
        path: 'wallet',
        parentNavigatorKey: root,
        builder: (_, state) => WalletHistoryScreen(studentId: id(state)),
      ),
      GoRoute(
        path: 'sms',
        parentNavigatorKey: root,
        builder: (_, state) => StudentSmsScreen(studentId: id(state)),
      ),
    ],
  );
}
