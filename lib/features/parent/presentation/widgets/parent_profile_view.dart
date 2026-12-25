import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/profile_account_actions.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/language_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_logout_button.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_section.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_version_label.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/sounds_level_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/theme_mode_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// Safe profile screen for `Role.parent`: never calls CRM endpoints like `GET /User/me`
/// (which return 403 for parents per `nizom-docs/api/parent-auth.md`).
class ParentProfileView extends ConsumerWidget {
  const ParentProfileView({super.key, required this.user});

  final AuthUser user;

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.logoutConfirm,
      message: l10n.profileLogoutHint,
      confirmLabel: l10n.logout,
      danger: true,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
  }

  Future<void> _logoutAll(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.logoutAllConfirmTitle,
      message: l10n.logoutAllConfirmMessage,
      confirmLabel: l10n.logoutAllConfirm,
      danger: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(profileAccountActionsProvider).logoutAll();
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sounds = ref.watch(soundsLevelProvider);
    final hasName = user.fullName.isNotEmpty;
    final displayName = hasName ? user.fullName : l10n.roleParent;

    return ListView(
      padding: context.screenPadding,
      children: [
        Text(l10n.navProfile, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.s3),
        AppCard(
          child: Row(
            children: [
              UserAvatar(name: displayName, radius: 28),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: theme.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasName) ...[
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        user.role.label(l10n),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        ProfileSection(
          label: l10n.profileSectionAccount,
          rows: [
            ProfileRow(
              icon: LucideIcons.monitorSmartphone,
              title: l10n.logoutAll,
              onTap: () => _logoutAll(context, ref),
            ),
          ],
        ),
        ProfileSection(
          label: l10n.profileSectionApp,
          rows: [
            ProfileRow(
              icon: LucideIcons.globe,
              title: l10n.language,
              value: LanguageOption.byCode(
                ref.watch(localeProvider).languageCode,
              ).nativeName,
              onTap: () => LanguageSheet.show(context),
            ),
            ProfileRow(
              icon: ref.watch(themeModeProvider).icon,
              title: l10n.theme,
              value: ref.watch(themeModeProvider).label(l10n),
              onTap: () => ThemeModeSheet.show(context),
            ),
            ProfileRow(
              icon: sounds.icon,
              title: l10n.sounds,
              value: sounds.label(l10n),
              onTap: () => SoundsLevelSheet.show(context),
            ),
            ProfileRow(
              icon: LucideIcons.headset,
              title: l10n.profileSupport,
              onTap: () => LoginHelpSheet.show(context),
            ),
          ],
        ),
        ProfileLogoutButton(onLogout: () => _logout(context, ref)),
        const SizedBox(height: AppSpacing.s3),
        const ProfileVersionLabel(),
      ],
    );
  }
}
