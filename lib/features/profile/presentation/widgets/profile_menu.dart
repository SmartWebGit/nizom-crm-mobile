import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/profile_account_actions.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/center_picker_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/language_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/open_change_email.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_section.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_student_wallet_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/sounds_level_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/theme_mode_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// The rows of the profile in groups: "Work" (a mentor's week, "My tasks" of a mentor or a user,
/// a SuperAdmin's center), "Study" (a
/// student's wallet and mentor comments), "Account" (email, password, sign out everywhere) and
/// "App" (language, theme, help). They work even when the person's card does not load.
class ProfileMenu extends ConsumerWidget {
  const ProfileMenu({
    super.key,
    required this.role,
    required this.user,
    required this.centerLabel,
  });

  final Role? role;

  /// `null` until `GET /User/me` answers.
  final UserProfile? user;

  /// The center in use; `null` when not known.
  final String? centerLabel;

  Future<void> _changePassword(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.changePasswordSuccess;
    final changed = await ChangePasswordSheet.show(context);
    if (changed) messenger.showSuccess(successMessage);
  }

  /// "Sign out on all devices": this phone goes to the login screen at once, the others within
  /// 30 minutes (when their access token runs out).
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
    if (!confirmed) return;
    try {
      await ref.read(profileAccountActionsProvider).logoutAll();
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final profile = user;
    final sounds = ref.watch(soundsLevelProvider);

    final work = [
      if (role == Role.mentor)
        ProfileRow(
          icon: LucideIcons.calendarRange,
          title: l10n.mentorWeeklySchedule,
          onTap: () => context.push(AppRoutes.profileSchedule),
        ),
      if (role == Role.mentor || role == Role.user)
        ProfileRow(
          icon: LucideIcons.listChecks,
          title: l10n.tasksMyTitle,
          onTap: () => context.push(AppRoutes.tasks),
        ),
      if (role == Role.superAdmin)
        ProfileRow(
          icon: LucideIcons.building2,
          title: l10n.fieldCenter,
          subtitle: centerLabel ?? l10n.allCenters,
          onTap: () => CenterPickerSheet.show(context),
        ),
    ];

    final studentId = profile != null && profile.id > 0 ? profile.id : null;
    final latestComment = role == Role.student && studentId != null
        ? ref.watch(studentCommentsProvider(studentId)).value?.firstOrNull
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (work.isNotEmpty)
          ProfileSection(label: l10n.profileSectionWork, rows: work),
        if (role == Role.student)
          ProfileSection(
            label: l10n.profileSectionStudy,
            rows: [
              ProfileStudentWalletRow(studentId: studentId),
              ProfileRow(
                icon: LucideIcons.messageSquareText,
                title: l10n.studentMentorCommentsTitle,
                subtitle: latestComment?.comment,
                onTap: () => context.push(AppRoutes.studentComments),
              ),
            ],
          ),
        ProfileSection(
          label: l10n.profileSectionAccount,
          rows: [
            ProfileRow(
              icon: LucideIcons.mail,
              title: l10n.fieldEmail,
              subtitle: profile == null
                  ? null
                  : profile.email ?? l10n.notSpecifiedMasculine,
              locked: isReadOnly,
              onTap: () => openChangeEmail(context, profile?.email),
            ),
            ProfileRow(
              icon: LucideIcons.keyRound,
              title: l10n.profileChangePassword,
              // Works in a read-only center too: it changes only the person's own sign-in.
              onTap: () => _changePassword(context),
            ),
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
      ],
    );
  }
}
