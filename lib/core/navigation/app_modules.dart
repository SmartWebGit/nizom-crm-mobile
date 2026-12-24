import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_routes.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

// Whoever opens a screen of the bar needs its path too.
export 'package:nizom_crm_mobile/core/navigation/app_routes.dart';

/// One entry of the bottom navigation and of the home quick links. A new module is one more item
/// in [appModules] (plus its route in the router and, if protected, in `routeRoles`).
class AppModule {
  const AppModule({
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isVisibleFor,
  });

  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations l10n) label;
  final bool Function(Role role) isVisibleFor;
}

bool _everyone(Role role) => true;

/// Same visibility rules as the web sidebar (`navigation.ts` + `useCan`).
///
/// Mentor (DESIGN.md, "Нижнее меню"): Сегодня, Группы, Кластеры, Зарплата, Профиль. The mentor's home
/// is the same route as everyone's, only named and drawn as "Today".
///
/// Student (the web's student desk, no canvas): Главная, Группы, Расписание, Профиль.
final List<AppModule> appModules = [
  AppModule(
    path: AppRoutes.home,
    icon: LucideIcons.calendarDays,
    selectedIcon: LucideIcons600.calendarDays,
    label: (l10n) => l10n.navToday,
    isVisibleFor: (role) => role == Role.mentor,
  ),
  AppModule(
    path: AppRoutes.home,
    icon: LucideIcons.house,
    selectedIcon: LucideIcons600.house,
    label: (l10n) => l10n.navHome,
    isVisibleFor: (role) => role != Role.mentor,
  ),
  AppModule(
    path: AppRoutes.groups,
    icon: LucideIcons.users,
    selectedIcon: LucideIcons600.users,
    label: (l10n) => l10n.navGroups,
    isVisibleFor: (role) =>
        can(role, AppAction.groupsView) ||
        role == Role.mentor ||
        role == Role.student,
  ),
  AppModule(
    path: AppRoutes.studentSchedule,
    icon: LucideIcons.calendarDays,
    selectedIcon: LucideIcons600.calendarDays,
    label: (l10n) => l10n.navSchedule,
    isVisibleFor: (role) => role == Role.student,
  ),
  AppModule(
    path: AppRoutes.clusterGroups,
    icon: LucideIcons.layers,
    selectedIcon: LucideIcons600.layers,
    label: (l10n) => l10n.navClusters,
    isVisibleFor: (role) => role == Role.mentor,
  ),
  AppModule(
    path: AppRoutes.mySalary,
    icon: LucideIcons.wallet,
    selectedIcon: LucideIcons600.wallet,
    label: (l10n) => l10n.navSalary,
    isVisibleFor: (role) => role == Role.mentor,
  ),
  AppModule(
    path: AppRoutes.students,
    icon: LucideIcons.graduationCap,
    selectedIcon: LucideIcons600.graduationCap,
    label: (l10n) => l10n.navStudents,
    isVisibleFor: (role) => can(role, AppAction.studentsViewSensitive),
  ),
  AppModule(
    path: AppRoutes.more,
    icon: LucideIcons.layoutGrid,
    selectedIcon: LucideIcons600.layoutGrid,
    label: (l10n) => l10n.navMore,
    isVisibleFor: (role) => canAccessPath(role, AppRoutes.more),
  ),
  AppModule(
    path: AppRoutes.profile,
    icon: LucideIcons.user,
    selectedIcon: LucideIcons600.user,
    label: (l10n) => l10n.navProfile,
    isVisibleFor: _everyone,
  ),
];

List<AppModule> visibleModules(Role role) =>
    appModules.where((module) => module.isVisibleFor(role)).toList();
