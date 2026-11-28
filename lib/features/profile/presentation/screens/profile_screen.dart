import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_sheet.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/providers/center_options_provider.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/center_picker_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/open_change_email.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_logout_button.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_menu_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_personal_info_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_section_caption.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_version_label.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/subscription_readonly_banner.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_snack_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_selector.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/theme_mode_selector.dart';

/// "Profile" (DESIGN.md, "Профиль"): the person's card, language and theme, the list of actions,
/// "Sign out" and the app version. Salary and groups have their own tabs. Everything but the card
/// works even when the card cannot load.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _openChangePhoto(
    BuildContext context,
    WidgetRef ref,
    UserProfile user,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.updateProfilePictureSuccess;
    final updated = await UpdateProfilePictureSheet.show(
      context,
      currentImageUrl: user.imageUrl,
      userName: user.fullName,
    );
    if (updated) {
      ref.invalidate(userProfileProvider);
      messenger.showSuccess(successMessage);
    }
  }

  Future<void> _openChangePassword(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.changePasswordSuccess;
    final changed = await ChangePasswordSheet.show(context);
    if (changed) messenger.showSuccess(successMessage);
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
    final options = ref.watch(centerOptionsProvider).valueOrNull;
    if (options != null) {
      for (final option in options) {
        if (option.id == selectedCenterId) return option.name;
      }
    }
    return user.centerName ?? context.l10n.allCenters;
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(studentStudySummaryProvider);
    try {
      final _ = await ref.refresh(userProfileProvider.future);
    } on Object {
      // The card shows its own error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(userProfileProvider);
    final user = profile.valueOrNull;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final role = user?.role ?? ref.watch(currentRoleProvider);
    final study = user != null && role == Role.student && user.id > 0
        ? ref.watch(studentStudySummaryProvider(user.id)).valueOrNull
        : null;
    final centerLabel = user == null ? null : _centerLabel(context, ref, user);

    return RefreshIndicator(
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
            ProfileHeader(
              profile: user,
              displayCenterName: centerLabel,
              isStudying: study != null ? study.activeGroupsCount > 0 : null,
              studyingSince: study?.studyingSince,
              onChangePhoto: isReadOnly
                  ? null
                  : () => _openChangePhoto(context, ref, user),
            )
          else if (profile.hasError)
            BlockErrorCard(
              message: errorMessage(l10n, profile.error!),
              onRetry: () => ref.invalidate(userProfileProvider),
            )
          else
            const SkeletonGroup(child: ProfileHeaderSkeleton()),
          const SizedBox(height: AppSpacing.s4),
          ProfileSectionCaption(l10n.language),
          const LanguageSelector(),
          const SizedBox(height: AppSpacing.s4),
          ProfileSectionCaption(l10n.theme),
          const ThemeModeSelector(),
          const SizedBox(height: AppSpacing.s4),
          ProfileMenuCard(
            onChangePassword: isReadOnly
                ? null
                : () => _openChangePassword(context),
            onChangeEmail: isReadOnly
                ? null
                : () => openChangeEmail(context, ref, user?.email),
            onPersonalInfo: user != null && role != Role.student
                ? () => ProfilePersonalInfoSheet.show(context, user)
                : null,
            onCabinet: role == Role.student
                ? () => context.push(AppRoutes.studentCabinet)
                : null,
            onSchedule: role == Role.mentor
                ? () => context.push(AppRoutes.profileSchedule)
                : null,
            centerName: role == Role.superAdmin
                ? centerLabel ?? l10n.allCenters
                : null,
            onCenter: role == Role.superAdmin
                ? () => CenterPickerSheet.show(context)
                : null,
            onSupport: () => LoginHelpSheet.show(context),
          ),
          const SizedBox(height: AppSpacing.s4),
          ProfileLogoutButton(onLogout: () => _logout(context, ref)),
          const SizedBox(height: AppSpacing.s3),
          const ProfileVersionLabel(),
        ],
      ),
    );
  }
}
