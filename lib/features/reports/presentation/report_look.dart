import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// How a report looks in the list (web `reports/configs/catalog.ts`): the tone of its section and
/// an icon of its own where the section's says too little. The catalog comes from the server, so a
/// report or a section it adds later still shows, with a plain look.
({IconData icon, AppTone tone}) reportLook(ReportDef report) {
  final (:icon, :tone) = reportSectionLook(report.section);
  return (icon: _reportIcons[report.key] ?? icon, tone: tone);
}

/// The look of a section of the catalog, by its key.
({IconData icon, AppTone tone}) reportSectionLook(String section) =>
    switch (section) {
      'students' => (icon: LucideIcons.users, tone: AppTone.info),
      'money' => (icon: LucideIcons.wallet, tone: AppTone.success),
      'payments' => (icon: LucideIcons.handCoins, tone: AppTone.warning),
      'groups' => (icon: LucideIcons.bookOpen, tone: AppTone.info),
      'study' => (icon: LucideIcons.graduationCap, tone: AppTone.info),
      'staff' => (icon: LucideIcons.userCheck, tone: AppTone.neutral),
      'leads' => (icon: LucideIcons.inbox, tone: AppTone.info),
      _ => (icon: LucideIcons.fileChartColumn, tone: AppTone.neutral),
    };

const _reportIcons = <String, IconData>{
  'cash-flow': LucideIcons.wallet,
  'forecast': LucideIcons.chartLine,
  'retention': LucideIcons.repeat,
  'student-movement': LucideIcons.repeat,
  'attendance': LucideIcons.clipboardCheck,
  'mentor-lessons': LucideIcons.calendarCheck,
  'timesheet': LucideIcons.calendarClock,
  'payroll': LucideIcons.banknote,
  'classrooms': LucideIcons.doorOpen,
  'sms': LucideIcons.messageSquare,
  'tasks': LucideIcons.clipboardList,
};

extension ReportPeriodTypeText on ReportPeriodType {
  /// What time a report covers, under its name in the list.
  String caption(AppLocalizations l10n) => switch (this) {
    ReportPeriodType.range => l10n.reportsKindRange,
    ReportPeriodType.month => l10n.reportsKindMonth,
    ReportPeriodType.months => l10n.reportsKindMonths,
    ReportPeriodType.none => l10n.reportsKindNone,
  };
}
