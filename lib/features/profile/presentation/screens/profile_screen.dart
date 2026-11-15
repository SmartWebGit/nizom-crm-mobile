import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_logout_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_menu_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/settings_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.comingSoon)));
  }

  Future<void> _openChangePassword(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.changePasswordSuccess;
    final changed = await ChangePasswordSheet.show(context);
    if (changed) {
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.logoutConfirm,
      confirmLabel: l10n.logout,
      danger: true,
    );
    if (confirmed) await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(userProfileProvider);
    final isReadOnly = ref.watch(isReadOnlyProvider);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(userProfileProvider.future),
      child: ListView(
        padding: context.screenPadding,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Text(l10n.navProfile, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.s4),
          AsyncValueView(
            value: profile,
            onRetry: () => ref.invalidate(userProfileProvider),
            loading: const ProfileHeaderSkeleton(),
            data: (data) => ProfileHeader(
              profile: data,
              onChangePhoto: isReadOnly ? null : () => _showComingSoon(context),
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          const SettingsCard(),
          const SizedBox(height: AppSpacing.s4),
          ProfileMenuCard(
            centerName: profile.valueOrNull?.centerName,
            changePasswordEnabled: !isReadOnly,
            onChangePassword: () => _openChangePassword(context),
            onSupport: () => LoginHelpSheet.show(context),
          ),
          const SizedBox(height: AppSpacing.s4),
          ProfileLogoutCard(onLogout: () => _logout(context, ref)),
        ],
      ),
    );
  }
}
