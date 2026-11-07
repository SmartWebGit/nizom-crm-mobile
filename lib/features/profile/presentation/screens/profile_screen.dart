import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_details_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/settings_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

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
    final profile = ref.watch(userProfileProvider);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(userProfileProvider.future),
      child: ListView(
        padding: context.screenPadding,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          AsyncValueView(
            value: profile,
            onRetry: () => ref.invalidate(userProfileProvider),
            loading: const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s6),
              child: Column(
                children: [
                  SkeletonBox(width: 88, height: 88, radius: 44),
                  SizedBox(height: AppSpacing.s4),
                  SkeletonBox(width: 180, height: 20),
                ],
              ),
            ),
            data: (data) => Column(
              children: [
                ProfileHeader(profile: data),
                const SizedBox(height: AppSpacing.s5),
                ProfileDetailsCard(profile: data),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          const SettingsCard(),
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: context.l10n.logout,
            icon: Icons.logout,
            variant: AppButtonVariant.tonal,
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
    );
  }
}
