import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Placeholder of [ProfileHeader] while `GET /api/User/me` is loading.
class ProfileHeaderSkeleton extends StatelessWidget {
  const ProfileHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Row(
        children: [
          SkeletonBox(width: 64, height: 64, radius: 32),
          SizedBox(width: AppSpacing.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 160, height: 18),
                SizedBox(height: AppSpacing.s2),
                SkeletonBox(width: 110, height: 14),
                SizedBox(height: AppSpacing.s1),
                SkeletonBox(width: 130, height: 14),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.s3),
          SkeletonBox(
            width: AppSizes.buttonMedium,
            height: AppSizes.buttonMedium,
            radius: AppRadius.md,
          ),
        ],
      ),
    );
  }
}
