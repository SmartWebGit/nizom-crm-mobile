import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_photo_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The person's card on top of the profile: blue with an edge, like the lesson on Today. The photo
/// (a tap changes it), name, role and center, and a white button to the details. A student also gets
/// the study status.
class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({
    super.key,
    required this.profile,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
    this.centerName,
    this.study,
    this.onChangePhoto,
  });

  final UserProfile profile;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;
  final String? centerName;

  /// Student only; `null` until it loads.
  final StudentStudySummary? study;

  /// `null` while the subscription is paused: the photo cannot be changed.
  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final onFace = colors.onSuccess;
    final summary = study;
    final since = summary?.studyingSince;
    final studying = summary != null && summary.activeGroupsCount > 0;

    final lines = [
      ?profile.role?.label(l10n),
      ?centerName,
      if (studying)
        since == null
            ? l10n.studentStudyingNow
            : l10n.studentStudyingSinceDate(formatDate(since))
      else if (summary != null && since != null)
        l10n.studentStudyingSinceShort(formatDate(since)),
    ];

    return EdgePressable(
      onTap: null,
      face: colors.primaryFill,
      edge: colors.primaryEdge,
      borderRadius: AppRadius.lgBorder,
      edgeHeight: 4,
      semanticsButton: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ProfilePhotoButton(profile: profile, onTap: onChangePhoto),
                const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.fullName,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.headlineSmall?.copyWith(color: onFace),
                      ),
                      for (final line in lines) ...[
                        const SizedBox(height: AppSpacing.s1 / 2),
                        Text(
                          line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: onFace.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                      if (summary != null && !studying) ...[
                        const SizedBox(height: AppSpacing.s1h),
                        _HeroBadge(text: l10n.studentNotStudying),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: actionLabel,
              icon: actionIcon,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: onAction,
            ),
          ],
        ),
      ),
    );
  }
}

/// A word on a translucent white plate.
class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final onFace = context.appColors.onSuccess;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: onFace.withValues(alpha: 0.18),
        borderRadius: AppRadius.smBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s2,
          vertical: AppSpacing.s1,
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: onFace, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
