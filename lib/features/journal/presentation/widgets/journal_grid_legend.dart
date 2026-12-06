import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_status_style.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_type_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';

/// One line that says what the plates of the table mean: the four statuses in the attendance
/// layer; the scales and "—" in the grades layer. Wraps when the words do not fit.
class JournalGridLegend extends StatelessWidget {
  const JournalGridLegend({
    super.key,
    required this.hasExam,
    required this.layer,
  });

  /// The month has an exam, so its scale is explained too.
  final bool hasExam;
  final JournalRowMode layer;

  static const double _swatch = 16;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    Widget status(AttendanceStatus status, String label) {
      final look = JournalStatusStyle.of(context, status);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: look.fill,
              borderRadius: AppRadius.smBorder,
            ),
            child: SizedBox.square(
              dimension: _swatch,
              child: Icon(StatusKey.iconOf(status), size: 12, color: look.text),
            ),
          ),
          const SizedBox(width: AppSpacing.s1),
          Text(label, style: style),
        ],
      );
    }

    return Wrap(
      spacing: AppSpacing.s2h,
      runSpacing: AppSpacing.s1,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: layer == JournalRowMode.attendance
          ? [
              status(AttendanceStatus.present, l10n.journalLegendPresent),
              status(AttendanceStatus.late, l10n.journalLegendLate),
              status(AttendanceStatus.absent, l10n.journalLegendAbsent),
              status(AttendanceStatus.excused, l10n.journalLegendExcused),
            ]
          : [
              Text(
                l10n.journalLegendRegular(LessonType.regular.maxGrade.toInt()),
                style: style,
              ),
              if (hasExam) const JournalTypeBadge(type: LessonType.exam),
              Text(l10n.journalLegendNoGrade, style: style),
            ],
    );
  }
}
