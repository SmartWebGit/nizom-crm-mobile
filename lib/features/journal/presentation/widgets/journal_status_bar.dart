import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';

/// The bar: present, late, absent, excused, in that order (the order of the keys); the rest of the
/// track is the students not marked yet.
class JournalStatusBar extends StatelessWidget {
  const JournalStatusBar({super.key, required this.counts});

  final JournalCounts counts;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final segments = [
      (counts.present, colors.success),
      (counts.late, colors.warning),
      (counts.absent, Theme.of(context).colorScheme.error),
      (counts.excused, colors.neutral),
      (counts.unmarked, colors.track),
    ];

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.smBorder,
        child: SizedBox(
          height: AppSpacing.s2h,
          child: counts.total == 0
              ? ColoredBox(color: colors.track)
              : Row(
                  // A `ColoredBox` without a child is 0 high unless the row stretches it.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (count, color) in segments)
                      if (count > 0)
                        Expanded(
                          flex: count,
                          child: ColoredBox(color: color),
                        ),
                  ],
                ),
        ),
      ),
    );
  }
}
