import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/attendance_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

import 'journal_student_row.dart';

/// Placeholder of the day while it loads: the same blocks in the same order as
/// `JournalDayView`, so nothing jumps when the data arrives.
class JournalDaySkeleton extends StatelessWidget {
  const JournalDaySkeleton({super.key, this.rows = 5});

  /// How many student rows to draw.
  final int rows;

  static const double _topicHeight = 176;
  static const double _summaryHeight = 96;
  static const double _badgeHeight = 24;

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
                width: JournalStudentRow.attendanceWidth,
                height: AppSizes.buttonSmall,
                radius: AppRadius.md,
              ),
              SkeletonBox(
                width: JournalStudentRow.attendanceWidth,
                height: _badgeHeight,
                radius: _badgeHeight / 2,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          for (var i = 0; i < rows; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s2),
              child: Row(
                children: [
                  SkeletonBox(
                    width: JournalStudentRow.avatarRadius * 2,
                    height: JournalStudentRow.avatarRadius * 2,
                    radius: JournalStudentRow.avatarRadius,
                  ),
                  SizedBox(width: AppSpacing.s3),
                  Expanded(child: SkeletonBox(height: AppSpacing.s5)),
                  SizedBox(width: AppSpacing.s2),
                  SkeletonBox(
                    width: JournalStudentRow.attendanceWidth,
                    height: AttendanceChip.height,
                    radius: AttendanceChip.height / 2,
                  ),
                  SizedBox(width: AppSpacing.s3),
                  SkeletonBox(
                    width: GradeTile.width,
                    height: GradeTile.height,
                    radius: AppRadius.sm,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
