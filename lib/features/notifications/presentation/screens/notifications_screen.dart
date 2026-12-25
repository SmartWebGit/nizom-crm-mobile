import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/close_and_push.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_destination.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/widgets/notification_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_swipe_away.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// The bell's list (DESIGN.md, "Уведомления"): back, title, "Прочитать все"; folder tabs
/// "Все / Непрочитанные N"; the rows, page after page. Opening it clears the bell's badge; a tap
/// marks the row read and opens its screen (`notificationLocation`), when it has one; a swipe to the
/// left takes the row out of the list for good.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    // After the first frame: a provider may not change while the tree is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(notificationsProvider(false).notifier).markSeen();
    });
  }

  Future<void> _open(AppNotification notification) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final location = notificationLocation(
      notification,
      ref.read(currentRoleProvider),
    );
    final router = location == null ? null : GoRouter.of(context);
    try {
      await ref
          .read(notificationsProvider(_unreadOnly).notifier)
          .markRead(notification);
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
      return;
    }
    // Only while the person is still here: after "back" there is nothing to leave.
    if (location != null && router != null && mounted) {
      closeAndPush(router, location);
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

  /// `false`: the server refused, the row comes back.
  Future<bool> _archive(AppNotification notification) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref
          .read(notificationsProvider(_unreadOnly).notifier)
          .archive(notification);
      return true;
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final page = ref.watch(notificationsProvider(_unreadOnly));
    // From the server: the list holds only the pages loaded so far.
    final unread =
        ref.watch(unreadNotificationsCountProvider).value?.total ?? 0;
    // The branch is said when the list mixes several of them, and always to whoever watches all the
    // branches: one page of one branch does not say which.
    final centers = {
      for (final item in page.value?.items ?? const <AppNotification>[])
        ?item.centerName,
    };
    final role = ref.watch(currentRoleProvider);
    final showCenter =
        centers.length > 1 || role == Role.superAdmin || role == Role.parent;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.notificationsTitle),
        actions: [
          if (unread > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppButton(
                label: l10n.notificationsReadAll,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.small,
                expanded: false,
                onPressed: _readAll,
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          AppSpacing.s2,
          AppSpacing.screenH,
          AppSpacing.s2,
        ),
        child: FolderTabs<bool>(
          expand: true,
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
          child: PagedListView<AppNotification>(
            value: page,
            padding: const EdgeInsets.all(AppSpacing.s2),
            separatorHeight: AppSpacing.s1h,
            // Already on the white panel under the folder tabs.
            framedEmpty: false,
            emptyMessage: _unreadOnly
                ? l10n.notificationsEmptyUnread
                : l10n.notificationsEmpty,
            onRefresh: () {
              ref.invalidate(unreadNotificationsCountProvider);
              return ref.refresh(notificationsProvider(_unreadOnly).future);
            },
            onLoadMore: () => ref
                .read(notificationsProvider(_unreadOnly).notifier)
                .loadMore(),
            itemKey: (item) => item.id,
            itemBuilder: (context, item) => AppSwipeAway(
              id: item.id,
              icon: LucideIcons.archive,
              label: l10n.notificationsArchive,
              onRemove: () => _archive(item),
              child: NotificationRow(
                notification: item,
                showCenter: showCenter,
                onTap: () => _open(item),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
