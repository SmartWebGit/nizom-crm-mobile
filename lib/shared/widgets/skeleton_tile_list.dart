import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_group.dart';

/// Loading rows shaped like real `AppTile` rows (DESIGN.md, "Состояния"): a white card with its
/// border, an avatar square, two text bars and a badge on the right, 6 apart. The screen does not
/// jump when the data arrives. Put it where the rows will be (it does not scroll by itself).
class SkeletonTileList extends StatelessWidget {
  const SkeletonTileList({super.key, this.itemCount = 3, this.avatar = true});

  final int itemCount;

  /// `false`: rows that start with text (a time tile is drawn as a square anyway).
  final bool avatar;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SkeletonGroup(
      child: Column(
        children: [
          for (var i = 0; i < itemCount; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s1h),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: AppRadius.mdBorder,
                border: Border.all(
                  color: colors.border,
                  width: AppSizes.border,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: AppSpacing.s2h,
                ),
                child: Row(
                  children: [
                    if (avatar) ...[
                      const SkeletonBox(
                        width: AppSizes.avatar,
                        height: AppSizes.avatar,
                        radius: AppRadius.avatar,
                      ),
                      const SizedBox(width: AppSpacing.s2h),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            widthFactor: i.isEven ? 0.7 : 0.55,
                            child: const SkeletonBox(height: 12, radius: 6),
                          ),
                          const SizedBox(height: AppSpacing.s1h),
                          FractionallySizedBox(
                            widthFactor: i.isEven ? 0.4 : 0.3,
                            child: const SkeletonBox(height: 10, radius: 5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    const SkeletonBox(
                      width: 40,
                      height: 24,
                      radius: AppRadius.sm,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
