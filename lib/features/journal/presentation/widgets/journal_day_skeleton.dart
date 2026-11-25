import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Placeholder of the day while it loads: the same blocks in the same order as
/// `JournalDayView`, so nothing jumps when the data arrives.
class JournalDaySkeleton extends StatelessWidget {
  const JournalDaySkeleton({super.key, this.rows = 5});

  /// How many student rows to draw.
  final int rows;

  static const double _topicHeight = 176;
  static const double _summaryHeight = 96;
  static const double _badgeHeight = 24;
  static const double _actionWidth = 112;

  @override
  Widget build(BuildContext context) {
    return SkeletonGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkeletonBox(height: _topicHeight, radius: AppRadius.lg),
          const SizedBox(height: AppSpacing.s3),
          const SkeletonBox(height: _summaryHeight, radius: AppRadius.lg),
          const SizedBox(height: AppSpacing.s3),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(
                width: _actionWidth,
                height: AppSizes.buttonSmall,
                radius: AppRadius.md,
              ),
              SkeletonBox(
                width: _actionWidth,
                height: _badgeHeight,
                radius: AppRadius.sm,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          SkeletonTileList(itemCount: rows, avatar: false),
        ],
      ),
    );
  }
}
