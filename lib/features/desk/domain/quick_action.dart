import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_roles.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// One-press jumps into work, the web's `config/quickActions.ts`: "create X" opens the form over
/// whatever is on the screen, "open Y" goes to the screen. The keys of the home and the search show
/// the same ones, so a new action is one more line here (and in `runQuickAction` when it is a form).
enum QuickAction {
  acceptPayment.form(
    LucideIcons.handCoins,
    AppTone.success,
    AppAction.financeTransactionsCreate,
  ),
  createStudent.form(
    LucideIcons.userRoundPlus,
    AppTone.info,
    AppAction.studentsCreate,
  ),
  createCandidate.form(
    LucideIcons.userRoundSearch,
    AppTone.info,
    AppAction.candidatesCreate,
  ),
  createGroup.form(
    LucideIcons.usersRound,
    AppTone.info,
    AppAction.groupsCreate,
  ),
  createMentor.form(
    LucideIcons.presentation,
    AppTone.info,
    AppAction.mentorsCreate,
  ),
  createEmployee.form(
    LucideIcons.briefcaseBusiness,
    AppTone.neutral,
    AppAction.employeesCreate,
  ),
  debtors.screen(LucideIcons.circleAlert, AppTone.error, AppRoutes.debtors),
  cashFlow.screen(LucideIcons.wallet, AppTone.success, AppRoutes.financeIncome),
  cashControl.screen(
    LucideIcons.shieldCheck,
    AppTone.warning,
    AppRoutes.cashControl,
  ),
  schedule.screen(
    LucideIcons.calendarDays,
    AppTone.info,
    AppRoutes.dashboardSchedule,
  ),
  reports.screen(
    LucideIcons.fileChartColumn,
    AppTone.neutral,
    AppRoutes.reports,
  ),
  sms.screen(LucideIcons.send, AppTone.success, AppRoutes.smsNew);

  /// Opens a form that writes to the server: who may use it is a permission.
  const QuickAction.form(this.icon, this.tone, AppAction this.permission)
    : path = null;

  /// Opens a screen: who may use it is the rule of its [path].
  const QuickAction.screen(this.icon, this.tone, String this.path)
    : permission = null;

  final IconData icon;
  final AppTone tone;
  final AppAction? permission;
  final String? path;

  /// The action writes something, so a paused subscription locks it.
  bool get writes => path == null || this == QuickAction.sms;

  bool allowed(Role role) {
    // As on the list of employees: whoever has no role below their own has nobody to add.
    if (this == QuickAction.createEmployee &&
        EmployeeRoles.below(role).isEmpty) {
      return false;
    }
    final permission = this.permission;
    final path = this.path;
    return (permission == null || can(role, permission)) &&
        (path == null || canAccessPath(role, path));
  }

  String label(AppLocalizations l10n) => switch (this) {
    QuickAction.acceptPayment => l10n.topUpTitle,
    QuickAction.createStudent => l10n.studentCreateTitle,
    QuickAction.createCandidate => l10n.candidateCreate,
    QuickAction.createGroup => l10n.groupCreateTitle,
    QuickAction.createMentor => l10n.mentorCreateTitle,
    QuickAction.createEmployee => l10n.employeeCreateTitle,
    QuickAction.debtors => l10n.quickDebtors,
    QuickAction.cashFlow => l10n.quickCashFlow,
    QuickAction.cashControl => l10n.cashControlTitle,
    QuickAction.schedule => l10n.dashboardScheduleTitle,
    QuickAction.reports => l10n.reportsTitle,
    QuickAction.sms => l10n.smsNewCampaign,
  };
}
