import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/staff_home_view.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/greeting_card.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/mentor_today_view.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/module_links.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/user_home_view.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/widgets/parent_home_view.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_home_view.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    // The mentor's home is "Today" (DESIGN.md, "Экраны · Сегодня").
    if (user.role == Role.mentor) return MentorTodayView(user: user);
    // The student's home: next lesson, wallet, homework (the web's student desk).
    final studentId = ref.watch(selfStudentIdProvider);
    if (studentId != null) {
      return StudentHomeView(user: user, studentId: studentId);
    }
    // The branch's staff: the web's front-desk (Admin) and manager desks. A SuperAdmin works
    // across branches and gets a desk with that role (ROADMAP, stage 6).
    if (user.role == Role.admin || user.role == Role.manager) {
      return StaffHomeView(user: user);
    }
    if (user.role == Role.parent) {
      return const ParentHomeView();
    }
    if (user.role == Role.user) {
      return UserHomeView(user: user);
    }

    return ListView(
      padding: context.screenPadding,
      children: [
        GreetingCard(user: user),
        const SizedBox(height: AppSpacing.s4),
        ModuleLinks(role: user.role),
      ],
    );
  }
}
