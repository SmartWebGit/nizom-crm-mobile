import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/providers/center_options_provider.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/widgets/parent_profile_view.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_hero_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_logout_button.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_mentor_stats.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_menu.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_personal_info_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_student_stats.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_version_label.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_personal_info_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/subscription_readonly_banner.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// "Profile" (DESIGN.md, "Профиль"): the person's blue card, a mentor's numbers, the rows in groups,
/// "Sign out" and the app version. Everything but the card works even when the card cannot load.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  /// The profile reloads by itself after the upload (`ProfileAccountActions.updatePhoto`).
  Future<void> _changePhoto(BuildContext context, UserProfile user) async {
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.updateProfilePictureSuccess;
    final updated = await UpdateProfilePictureSheet.show(
      context,
      currentImageUrl: user.imageUrl,
      userName: user.fullName,
    );
    if (updated) messenger.showSuccess(successMessage);
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.logoutConfirm,
      message: l10n.profileLogoutHint,
      confirmLabel: l10n.logout,
      danger: true,
    );
    if (confirmed) {
      ref.read(selectedCenterIdProvider.notifier).select(null);
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  /// A SuperAdmin sees the center they picked; everyone else their own.
  String? _centerLabel(BuildContext context, WidgetRef ref, UserProfile user) {
    if (user.role != Role.superAdmin) return user.centerName;
    final selectedCenterId = ref.watch(selectedCenterIdProvider);
    if (selectedCenterId == null) return context.l10n.allCenters;
    final options = ref.watch(centerOptionsProvider).value;
    if (options != null) {
      for (final option in options) {
        if (option.id == selectedCenterId) return option.name;
      }
    }
    return user.centerName ?? context.l10n.allCenters;
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(studentStudySummaryProvider)
      ..invalidate(studentWalletAccountProvider)
      ..invalidate(studentPaymentSummaryProvider)
      ..invalidate(studentCommentsProvider)
      ..invalidate(studentDetailProvider)
      ..invalidate(mentorDashboardProvider);
    try {
      final _ = await ref.refresh(userProfileProvider.future);
    } on Object {
      // The card shows its own error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(currentUserProvider);
    if (authUser?.role == Role.parent) {
      return ParentProfileView(user: authUser!);
    }
    final l10n = context.l10n;
    final profile = ref.watch(userProfileProvider);
    final user = profile.value;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final role = user?.role ?? ref.watch(currentRoleProvider);
    final isStudent = role == Role.student;
    final centerLabel = user == null ? null : _centerLabel(context, ref, user);

    return AppRefresh(
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: context.screenPadding,
        children: [
          Text(l10n.navProfile, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.s3),
          if (isReadOnly) ...[
            const SubscriptionReadOnlyBanner(),
            const SizedBox(height: AppSpacing.s3),
          ],
          if (user != null)
            ProfileHeroCard(
              profile: user,
              centerName: centerLabel,
              study: isStudent && user.id > 0
                  ? ref.watch(studentStudySummaryProvider(user.id)).value
                  : null,
              actionLabel: l10n.profilePersonalInfoTitle,
              actionIcon: LucideIcons.idCard,
              onAction: () => isStudent
                  ? StudentPersonalInfoSheet.show(context, user)
                  : ProfilePersonalInfoSheet.show(context, user),
              onChangePhoto: isReadOnly
                  ? null
                  : () => _changePhoto(context, user),
            )
          else if (profile.hasError)
            BlockErrorCard(
              message: errorMessage(l10n, profile.error!),
              onRetry: () => ref.invalidate(userProfileProvider),
            )
          else
            const SkeletonGroup(child: ProfileHeroSkeleton()),
          if (role == Role.mentor) const ProfileMentorStats(),
          if (isStudent && user != null && user.id > 0)
            ProfileStudentStats(studentId: user.id),
          const SizedBox(height: AppSpacing.s4),
          ProfileMenu(role: role, user: user, centerLabel: centerLabel),
          ProfileLogoutButton(onLogout: () => _logout(context, ref)),
          const SizedBox(height: AppSpacing.s3),
          const ProfileVersionLabel(),
        ],
      ),
    );
  }
}
