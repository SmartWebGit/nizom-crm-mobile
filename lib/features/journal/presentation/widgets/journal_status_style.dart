import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// How one attendance status looks inside the month table and its legend: an icon (so the status
/// never rests on color alone), the text color and the tinted fill. The table and the legend ask
/// here, so they cannot disagree.
class JournalStatusStyle {
  const JournalStatusStyle({
    required this.icon,
    required this.text,
    required this.fill,
  });

  final IconData icon;
  final Color text;
  final Color fill;

  static JournalStatusStyle of(BuildContext context, AttendanceStatus status) {
    final colors = context.appColors;
    final (text, base) = switch (status.tone) {
      StatusTone.success => (colors.successText, colors.success),
      StatusTone.warning => (colors.warningText, colors.warning),
      StatusTone.error => (
        colors.errorText,
        Theme.of(context).colorScheme.error,
      ),
      StatusTone.info ||
      StatusTone.neutral => (colors.neutralText, colors.neutral),
    };
    return JournalStatusStyle(
      icon: _icon(status),
      text: text,
      fill: colors.tinted(base),
    );
  }

  static IconData _icon(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => Icons.check,
    AttendanceStatus.absent => Icons.close,
    AttendanceStatus.late => Icons.schedule,
    AttendanceStatus.excused => Icons.assignment_turned_in_outlined,
  };
}
