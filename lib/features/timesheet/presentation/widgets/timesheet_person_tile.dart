import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// A person of the month: who, worked days out of planned, and what needs a look (no schedule,
/// salary already approved, a teacher whose days come from the journal).
class TimesheetPersonTile extends StatelessWidget {
  const TimesheetPersonTile({
    super.key,
    required this.person,
    required this.onTap,
  });

  final TimesheetPerson person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final badges = <Widget>[
      if (!person.isMentor && !person.hasSchedule)
        StatusBadge(label: l10n.timesheetNoSchedule, tone: StatusTone.warning),
      if (person.isPayrollLocked)
        StatusBadge(label: l10n.timesheetPayrollLocked, tone: StatusTone.info),
      if (person.isMentor) StatusBadge(label: l10n.timesheetFromJournal),
    ];
    return AppTile(
      title: person.fullName,
      subtitle: person.isMentor
          ? l10n.salaryRoleMentor
          : l10n.salaryRoleEmployee,
      leading: UserAvatar(name: person.fullName, id: person.id),
      trailing: Text(
        l10n.timesheetPersonDays(person.workedDays, person.plannedDays),
        style: theme.textTheme.titleSmall,
      ),
      state: !person.isMentor && !person.hasSchedule
          ? TileState.attention
          : TileState.normal,
      onTap: onTap,
      bottom: badges.isEmpty
          ? null
          : Wrap(
              spacing: AppSpacing.s1h,
              runSpacing: AppSpacing.s1,
              children: badges,
            ),
    );
  }
}
