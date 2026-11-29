import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The shape of `ProfileHeroCard` while `GET /User/me` loads.
class ProfileHeroSkeleton extends StatelessWidget {
  const ProfileHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SkeletonBox(
                width: AppSizes.avatarHero,
                height: AppSizes.avatarHero,
                radius: AppRadius.lg,
              ),
              SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 160, height: 24),
                    SizedBox(height: AppSpacing.s2),
                    SkeletonBox(width: 120, height: 14),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s4),
          SkeletonBox(height: AppSizes.buttonMedium, radius: AppRadius.md),
        ],
      ),
    );
  }
}
