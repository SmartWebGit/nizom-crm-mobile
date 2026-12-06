import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_metrics.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Placeholder of the month table while it loads: a legend line, a header and a few rows, in the
/// same sizes as `JournalGridTable`, so nothing jumps when the data arrives.
class JournalMonthSkeleton extends StatelessWidget {
  const JournalMonthSkeleton({super.key, this.rows = 6});

  final int rows;

  static const double _legendHeight = 20;

  @override
  Widget build(BuildContext context) {
    return SkeletonGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkeletonBox(height: _legendHeight),
          const SizedBox(height: AppSpacing.s3),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = math.max(
                1,
                (constraints.maxWidth - JournalGridMetrics.nameWidth) ~/
                    JournalGridMetrics.cellWidth,
              );
              return Column(
                children: [
                  for (var row = 0; row < rows; row++)
                    SizedBox(
                      height: JournalGridMetrics.rowHeight,
                      child: Row(
                        children: [
                          const SizedBox(
                            width: JournalGridMetrics.nameWidth,
                            child: Padding(
                              padding: EdgeInsets.only(right: AppSpacing.s2),
                              child: SkeletonBox(height: AppSpacing.s5),
                            ),
                          ),
                          for (var column = 0; column < columns; column++)
                            const SizedBox(
                              width: JournalGridMetrics.cellWidth,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s1,
                                  vertical: AppSpacing.s2,
                                ),
                                child: SkeletonBox(radius: AppRadius.sm),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
