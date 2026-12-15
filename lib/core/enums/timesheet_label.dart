import 'package:nizom_crm_mobile/core/enums/timesheet_day_status.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Names of the absence reasons, in one place for the timesheet screens.
extension TimesheetAbsenceReasonLabel on TimesheetAbsenceReason {
  String label(AppLocalizations l10n) => switch (this) {
    TimesheetAbsenceReason.sick => l10n.timesheetReasonSick,
    TimesheetAbsenceReason.leave => l10n.timesheetReasonLeave,
    TimesheetAbsenceReason.truancy => l10n.timesheetReasonTruancy,
    TimesheetAbsenceReason.other => l10n.timesheetReasonOther,
  };
}
