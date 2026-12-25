import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/greeting_card.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_bell.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// Home screen for `Role.user` (an account without a CRM role yet): explains what to do next and
/// gives quick links to the few screens the role can open (tasks, notifications, profile).
class UserHomeView extends ConsumerWidget {
  const UserHomeView({super.key, required this.user});

  final AuthUser user;

  Future<void> _refresh(WidgetRef ref) async {
    try {
      final _ = await ref.refresh(unreadNotificationsCountProvider.future);
    } on Object {
      // Ignore refresh errors; the badge simply stays hidden.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final unread =
        ref.watch(unreadNotificationsCountProvider).value?.total ?? 0;

    return AppRefresh(
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: context.screenPadding,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.navHome, style: theme.textTheme.titleLarge),
              ),
              const TodayBell(),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          GreetingCard(user: user),
          const SizedBox(height: AppSpacing.s3),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIconSquare(
                  icon: LucideIcons.userCog,
                  background: colors.infoSoft,
                  foreground: colors.infoText,
                  edge: colors.infoSoft,
                  size: AppIconSquareSize.large,
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.userHomePendingTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        l10n.userHomePendingBody,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          AppTile(
            title: l10n.tasksMyTitle,
            subtitle: l10n.userHomeTasksSubtitle,
            leading: AppIconSquare(
              icon: LucideIcons.listChecks,
              background: colors.infoSoft,
              foreground: colors.infoText,
              edge: colors.infoSoft,
              size: AppIconSquareSize.large,
            ),
            onTap: () => context.push(AppRoutes.tasks),
          ),
          const SizedBox(height: AppSpacing.s2h),
          AppTile(
            title: l10n.notificationsTitle,
            subtitle: unread > 0
                ? l10n.userHomeUnreadCount(unread)
                : l10n.userHomeNotificationsSubtitle,
            leading: AppIconSquare(
              icon: LucideIcons.bell,
              background: colors.warningSoft,
              foreground: colors.warningText,
              edge: colors.warningSoft,
              size: AppIconSquareSize.large,
            ),
            onTap: () async {
              await context.push(AppRoutes.notifications);
              if (context.mounted) {
                ref.invalidate(unreadNotificationsCountProvider);
              }
            },
          ),
          const SizedBox(height: AppSpacing.s2h),
          AppTile(
            title: l10n.navProfile,
            subtitle: l10n.userHomeProfileSubtitle,
            leading: AppIconSquare(
              icon: LucideIcons.user,
              background: colors.neutralSoft,
              foreground: colors.neutralText,
              edge: colors.neutralSoft,
              size: AppIconSquareSize.large,
            ),
            onTap: () => context.go(AppRoutes.profile),
          ),
        ],
      ),
    );
  }
}
