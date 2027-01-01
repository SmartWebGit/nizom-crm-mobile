import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented_bar.dart';

/// The bar: present, late, absent, excused, in that order (the order of the keys); the rest of the
/// track is the students not marked yet.
class JournalStatusBar extends StatelessWidget {
  const JournalStatusBar({super.key, required this.counts});

  final JournalCounts counts;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ExcludeSemantics(
      child: AppSegmentedBar(
        emptyColor: colors.track,
        segments: [
          (value: counts.present, color: colors.success),
          (value: counts.late, color: colors.warning),
          (value: counts.absent, color: Theme.of(context).colorScheme.error),
          (value: counts.excused, color: colors.neutral),
          (value: counts.unmarked, color: colors.track),
        ],
      ),
    );
  }
}
