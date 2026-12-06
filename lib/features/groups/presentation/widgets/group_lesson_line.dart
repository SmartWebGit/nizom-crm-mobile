import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// One compact line of "Upcoming lessons" (DESIGN.md, "Группа"): day, time and a short note on a
/// tinted strip. Today is blue, an exam or a test amber, the rest grey. It opens nothing, so it
/// has no edge.
class GroupLessonLine extends StatelessWidget {
  const GroupLessonLine({
    super.key,
    required this.day,
    required this.time,
    this.note,
    this.today = false,
    this.special = false,
  });

  /// "Today" or "Fri, 27 Nov".
  final String day;
  final String time;

  /// "now", or the type of a lesson that is not a regular one.
  final String? note;
  final bool today;
  final bool special;

  static const double _minHeight = 36;
  static const double _dayWidth = 92;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final fill = today
        ? colors.primarySoft
        : special
        ? colors.warningSoft
        : colors.muted;
    final accent = today
        ? colors.primaryText
        : special
        ? colors.warningText
        : scheme.onSurfaceVariant;

    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: AppRadius.smBorder),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s2h,
            vertical: AppSpacing.s1,
          ),
          child: Row(
            children: [
              SizedBox(
                width: _dayWidth,
                child: Text(
                  day,
                  style: textTheme.bodySmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Expanded(child: Text(time, style: textTheme.labelMedium)),
              if (note != null)
                Text(
                  note!,
                  style: textTheme.bodySmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
