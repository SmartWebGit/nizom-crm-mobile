import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/change_email_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_logout_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_menu_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/settings_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/subscription_readonly_banner.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

/// Separate settings screen opened from the gear icon in the profile header (P1-1):
/// language, theme, change email, change password, support, about the app, and logout.
class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  Future<void> _openChangeEmail(
    BuildContext context,
    WidgetRef ref,
    String? currentEmail,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.changeEmailSuccess;
    final changed = await ChangeEmailSheet.show(
      context,
      initialEmail: currentEmail,
    );
    if (changed) {
      ref.invalidate(userProfileProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(successMessage)));
    }
  }

  Future<void> _openChangePassword(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.changePasswordSuccess;
    final changed = await ChangePasswordSheet.show(context);
    if (changed) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(successMessage)));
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
    if (confirmed) {
      ref.read(selectedCenterIdProvider.notifier).select(null);
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final currentEmail = ref.watch(userProfileProvider).valueOrNull?.email;
    final bottomPadding = MediaQuery.paddingOf(context).bottom + AppSpacing.s4;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          AppSpacing.s4,
          AppSpacing.screenH,
          bottomPadding,
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (isReadOnly) ...[
            const SubscriptionReadOnlyBanner(),
            const SizedBox(height: AppSpacing.s4),
          ],
          const SettingsCard(),
          const SizedBox(height: AppSpacing.s4),
          ProfileMenuCard(
            changeEmailEnabled: !isReadOnly,
            changePasswordEnabled: !isReadOnly,
            onChangeEmail: () => _openChangeEmail(context, ref, currentEmail),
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
