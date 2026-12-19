import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/more/domain/more_entry.dart';

/// Every screen of the "More" tab. A new screen of the staff is one more line here, plus its route
/// in the router and its rule (`routeRoles` from the web, or `mobileRouteRoles`).
final List<MoreEntry> moreEntries = [
  MoreEntry(
    section: MoreSection.money,
    path: AppRoutes.financeIncome,
    icon: LucideIcons.arrowDownToLine,
    tone: AppTone.success,
    label: (l10n) => l10n.financeIncomeTitle,
  ),
  MoreEntry(
    section: MoreSection.money,
    path: AppRoutes.financeExpenses,
    icon: LucideIcons.arrowUpFromLine,
    tone: AppTone.error,
    label: (l10n) => l10n.financeExpensesTitle,
  ),
  MoreEntry(
    section: MoreSection.money,
    path: AppRoutes.financeDay,
    icon: LucideIcons.wallet,
    tone: AppTone.info,
    label: (l10n) => l10n.financeDayTitle,
  ),
  MoreEntry(
    section: MoreSection.money,
    path: AppRoutes.debtors,
    icon: LucideIcons.circleAlert,
    tone: AppTone.error,
    label: (l10n) => l10n.deskDebtsSection,
  ),
  MoreEntry(
    section: MoreSection.money,
    path: AppRoutes.upcomingPayments,
    icon: LucideIcons.calendarClock,
    tone: AppTone.warning,
    label: (l10n) => l10n.deskUpcomingSection,
  ),
  MoreEntry(
    section: MoreSection.money,
    path: AppRoutes.debtWriteOffs,
    icon: LucideIcons.badgeMinus,
    tone: AppTone.neutral,
    label: (l10n) => l10n.debtWriteOffsTitle,
  ),
  MoreEntry(
    section: MoreSection.money,
    path: AppRoutes.salary,
    icon: LucideIcons.wallet,
    tone: AppTone.success,
    label: (l10n) => l10n.salaryTitle,
  ),
  MoreEntry(
    section: MoreSection.money,
    path: AppRoutes.timesheet,
    icon: LucideIcons.calendarCheck,
    tone: AppTone.info,
    label: (l10n) => l10n.timesheetTitle,
  ),
  MoreEntry(
    section: MoreSection.money,
    path: AppRoutes.cashControl,
    icon: LucideIcons.shieldCheck,
    tone: AppTone.warning,
    label: (l10n) => l10n.cashControlTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.activity,
    icon: LucideIcons.activity,
    tone: AppTone.info,
    label: (l10n) => l10n.activityTitle,
  ),
  MoreEntry(
    section: MoreSection.people,
    path: AppRoutes.tasks,
    icon: LucideIcons.listChecks,
    tone: AppTone.warning,
    label: (l10n) => l10n.tasksTitle,
  ),
  MoreEntry(
    section: MoreSection.people,
    path: AppRoutes.mentors,
    icon: LucideIcons.presentation,
    tone: AppTone.info,
    label: (l10n) => l10n.mentorsTitle,
  ),
  MoreEntry(
    section: MoreSection.people,
    path: AppRoutes.employees,
    icon: LucideIcons.briefcaseBusiness,
    tone: AppTone.neutral,
    label: (l10n) => l10n.employeesTitle,
  ),
  MoreEntry(
    section: MoreSection.people,
    path: AppRoutes.candidates,
    icon: LucideIcons.userPlus,
    tone: AppTone.info,
    label: (l10n) => l10n.candidatesTitle,
  ),
  MoreEntry(
    section: MoreSection.study,
    path: AppRoutes.unmarkedLessons,
    icon: LucideIcons.calendarX,
    tone: AppTone.error,
    label: (l10n) => l10n.unmarkedTitle,
  ),
  MoreEntry(
    section: MoreSection.study,
    path: AppRoutes.courses,
    icon: LucideIcons.bookMarked,
    tone: AppTone.info,
    label: (l10n) => l10n.coursesTitle,
  ),
  MoreEntry(
    section: MoreSection.study,
    path: AppRoutes.subjects,
    icon: LucideIcons.bookOpen,
    tone: AppTone.success,
    label: (l10n) => l10n.subjectsTitle,
  ),
  MoreEntry(
    section: MoreSection.study,
    path: AppRoutes.classrooms,
    icon: LucideIcons.doorOpen,
    tone: AppTone.warning,
    label: (l10n) => l10n.classroomsTitle,
  ),
  MoreEntry(
    section: MoreSection.study,
    path: AppRoutes.cohorts,
    icon: LucideIcons.layers,
    tone: AppTone.info,
    label: (l10n) => l10n.clustersCohortsTitle,
  ),
  MoreEntry(
    section: MoreSection.study,
    path: AppRoutes.clusters,
    icon: LucideIcons.libraryBig,
    tone: AppTone.success,
    label: (l10n) => l10n.clustersCatalogTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.financeMonth,
    icon: LucideIcons.chartColumn,
    tone: AppTone.info,
    label: (l10n) => l10n.financeMonthTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.reports,
    icon: LucideIcons.fileChartColumn,
    tone: AppTone.info,
    label: (l10n) => l10n.reportsTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.reportsAnalytics,
    icon: LucideIcons.chartLine,
    tone: AppTone.success,
    label: (l10n) => l10n.reportsAnalyticsTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.reportsAttention,
    icon: LucideIcons.triangleAlert,
    tone: AppTone.warning,
    label: (l10n) => l10n.reportsAttentionTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.dashboardFinance,
    icon: LucideIcons.wallet,
    tone: AppTone.success,
    label: (l10n) => l10n.dashboardFinanceTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.dashboardTrends,
    icon: LucideIcons.chartNoAxesColumn,
    tone: AppTone.info,
    label: (l10n) => l10n.dashboardTrendsTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.dashboardJournal,
    icon: LucideIcons.clipboardCheck,
    tone: AppTone.info,
    label: (l10n) => l10n.dashboardJournalTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.dashboardLessons,
    icon: LucideIcons.bookOpen,
    tone: AppTone.info,
    label: (l10n) => l10n.dashboardLessonsTitle,
  ),
  MoreEntry(
    section: MoreSection.reports,
    path: AppRoutes.dashboardSchedule,
    icon: LucideIcons.doorOpen,
    tone: AppTone.info,
    label: (l10n) => l10n.dashboardScheduleTitle,
  ),
  MoreEntry(
    section: MoreSection.settings,
    path: AppRoutes.smsTemplates,
    icon: LucideIcons.messageSquareText,
    tone: AppTone.info,
    label: (l10n) => l10n.smsTemplatesTitle,
  ),
  MoreEntry(
    section: MoreSection.settings,
    path: AppRoutes.sms,
    icon: LucideIcons.send,
    tone: AppTone.success,
    label: (l10n) => l10n.smsTitle,
  ),
  MoreEntry(
    section: MoreSection.settings,
    path: AppRoutes.notificationSettings,
    icon: LucideIcons.bellRing,
    tone: AppTone.warning,
    label: (l10n) => l10n.settingsNotificationsTitle,
  ),
  MoreEntry(
    section: MoreSection.settings,
    path: AppRoutes.printers,
    icon: LucideIcons.printer,
    tone: AppTone.neutral,
    label: (l10n) => l10n.settingsPrintersTitle,
  ),
  MoreEntry(
    section: MoreSection.settings,
    path: AppRoutes.audit,
    icon: LucideIcons.history,
    tone: AppTone.info,
    label: (l10n) => l10n.auditTitle,
  ),
  MoreEntry(
    section: MoreSection.settings,
    path: AppRoutes.exportLogs,
    icon: LucideIcons.fileDown,
    tone: AppTone.neutral,
    label: (l10n) => l10n.auditExportTitle,
  ),
  MoreEntry(
    section: MoreSection.settings,
    path: AppRoutes.loginLog,
    icon: LucideIcons.logIn,
    tone: AppTone.warning,
    label: (l10n) => l10n.auditLoginsTitle,
  ),
];

/// The entries [role] may open, by section, sections in their order; an empty section is left out.
Map<MoreSection, List<MoreEntry>> visibleMoreEntries(Role role) => {
  for (final section in MoreSection.values)
    if (moreEntries.any(
      (e) => e.section == section && canAccessPath(role, e.path),
    ))
      section: [
        for (final entry in moreEntries)
          if (entry.section == section && canAccessPath(role, entry.path))
            entry,
      ],
};
