import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/timesheet_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_hours.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A marked day (or, for a teacher, a day with lessons): the date, what was marked and the comment.
/// Not only colour says it: the icon and the words do too. A tap edits the mark; `null` is read-only.
class TimesheetDayTile extends StatelessWidget {
  const TimesheetDayTile({
    super.key,
    required this.day,
    required this.isMentor,
    required this.onTap,
  });

  final TimesheetDay day;
  final bool isMentor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = isMentor
        ? (day.isWorked ? l10n.timesheetDayLessons : l10n.timesheetDayNoLessons)
        : day.isWorked
        ? (day.hours > 0
              ? l10n.timesheetDayWorkedHours(formatHours(day.hours))
              : l10n.timesheetDayWorked)
        : l10n.timesheetDayAbsent;
    final extra = [?day.reason?.label(l10n), ?day.comment];
    return AppTile(
      title: formatDate(day.date),
      subtitle: [status, ...extra].join(' · '),
      subtitleMaxLines: 3,
      leading: Icon(day.isWorked ? LucideIcons.check : LucideIcons.x),
      state: day.isWorked ? TileState.normal : TileState.attention,
      onTap: onTap,
    );
  }
}
