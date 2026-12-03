import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/close_and_push.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/mentor_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/widgets/notification_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The mentor's notifications (DESIGN.md, "Уведомления"): back, title, "Прочитать все"; folder tabs
/// "Все / Непрочитанные N"; the rows. A tap marks the row read and, for a student who came in,
/// opens the group.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _unreadOnly = false;

  Future<void> _open(MentorNotification notification) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final groupId = notification.groupToOpen;
    final router = groupId == null ? null : GoRouter.of(context);
    try {
      await ref
          .read(notificationsProvider(_unreadOnly).notifier)
          .markRead(notification);
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
      return;
    }
    // Only while the person is still here: after "back" there is nothing to leave.
    if (groupId != null && router != null && mounted) {
      closeAndPush(router, '${AppRoutes.groups}/$groupId');
    }
  }

  Future<void> _readAll() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref.read(notificationsProvider(_unreadOnly).notifier).readAll();
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final async = ref.watch(notificationsProvider(_unreadOnly));
    // From the server: the list holds only the newest page.
    final unread = ref.watch(unreadNotificationsCountProvider).valueOrNull ?? 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () {
            ref.invalidate(unreadNotificationsCountProvider);
            return ref.refresh(notificationsProvider(_unreadOnly).future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.screenPadding,
            children: [
              Row(
                children: [
                  AppIconButton(
                    icon: LucideIcons.chevronLeft,
                    tooltip: l10n.actionBack,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.notificationsTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge,
                      ),
                    ),
                  ),
                  if (unread > 0)
                    AppButton(
                      label: l10n.notificationsReadAll,
                      variant: AppButtonVariant.outline,
                      size: AppButtonSize.small,
                      expanded: false,
                      onPressed: _readAll,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              FolderTabs<bool>(
                tabs: [
                  FolderTab(value: false, label: l10n.notificationsTabAll),
                  FolderTab(
                    value: true,
                    label: l10n.notificationsTabUnread,
                    count: unread,
                  ),
                ],
                selected: _unreadOnly,
                onChanged: (value) => setState(() => _unreadOnly = value),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  child: async.when(
                    skipLoadingOnRefresh: true,
                    loading: () => const SkeletonTileList(itemCount: 4),
                    error: (error, _) => ErrorState(
                      message: errorMessage(l10n, error),
                      onRetry: () =>
                          ref.invalidate(notificationsProvider(_unreadOnly)),
                    ),
                    data: _rows,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rows(List<MentorNotification> items) {
    final l10n = context.l10n;
    if (items.isEmpty) {
      return EmptyState(
        message: _unreadOnly
            ? l10n.notificationsEmptyUnread
            : l10n.notificationsEmpty,
        icon: LucideIcons.bell,
        // Already on the white panel under the folder tabs.
        framed: false,
      );
    }
    return ListEntrance(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, item) in items.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s1h),
            FadeSlideIn(
              index: index,
              child: NotificationRow(
                notification: item,
                onTap: () => _open(item),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
