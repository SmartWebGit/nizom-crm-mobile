import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_bell.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/widgets/notification_row.dart';
import 'package:nizom_crm_mobile/features/parent/domain/parent_child.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/providers/parent_providers.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/widgets/parent_child_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_pill.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Home screen of the parent cabinet: linked children across all branches, a switcher when there
/// are several, and the recent events filtered by the selected child (`extra.studentId`).
class ParentHomeView extends ConsumerWidget {
  const ParentHomeView({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    try {
      await Future.wait<Object?>([
        ref.refresh(parentChildrenProvider.future),
        ref.refresh(notificationsProvider(false).future),
        ref.refresh(unreadNotificationsCountProvider.future),
      ]);
    } on Object {
      // Each block renders its own error card with retry.
    }
  }

  Future<void> _markRead(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref
          .read(notificationsProvider(false).notifier)
          .markRead(notification);
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final childrenAsync = ref.watch(parentChildrenProvider);
    final selectedChildId = ref.watch(selectedParentChildIdProvider);
    final notificationsAsync = ref.watch(notificationsProvider(false));

    final children = childrenAsync.value ?? const <ParentChild>[];
    final effectiveChildId =
        selectedChildId != null && children.any((c) => c.id == selectedChildId)
        ? selectedChildId
        : null;

    final allItems =
        notificationsAsync.value?.items ?? const <AppNotification>[];
    final visibleItems = effectiveChildId == null
        ? allItems
        : [
            for (final item in allItems)
              if (item.link?.extraId('studentId') == effectiveChildId) item,
          ];

    return AppRefresh(
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: context.screenPadding,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.parentHomeTitle,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const TodayBell(),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          if (childrenAsync.isLoading && !childrenAsync.hasValue)
            const SkeletonTileList(itemCount: 2)
          else if (childrenAsync.hasError && !childrenAsync.hasValue)
            BlockErrorCard(
              message: errorMessage(l10n, childrenAsync.error!),
              onRetry: () => ref.invalidate(parentChildrenProvider),
            )
          else if (children.isEmpty)
            EmptyState(message: l10n.parentNoChildren)
          else ...[
            if (children.length > 1) ...[
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  AppChoicePill(
                    label: l10n.parentAllChildren,
                    selected: effectiveChildId == null,
                    onTap: () => ref
                        .read(selectedParentChildIdProvider.notifier)
                        .select(null),
                  ),
                  for (final child in children)
                    AppChoicePill(
                      label: child.fullName,
                      selected: effectiveChildId == child.id,
                      onTap: () => ref
                          .read(selectedParentChildIdProvider.notifier)
                          .select(child.id),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
            ],
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.s2),
              ParentChildCard(
                child: children[i],
                selected: effectiveChildId == children[i].id,
                onTap: children.length > 1
                    ? () => ref
                          .read(selectedParentChildIdProvider.notifier)
                          .select(
                            effectiveChildId == children[i].id
                                ? null
                                : children[i].id,
                          )
                    : null,
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.s5),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.parentEventsTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              AppButton(
                label: l10n.parentAllNotifications,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                expanded: false,
                onPressed: () async {
                  await context.push(AppRoutes.notifications);
                  if (context.mounted) {
                    ref.invalidate(notificationsProvider(false));
                    ref.invalidate(unreadNotificationsCountProvider);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          if (notificationsAsync.isLoading && !notificationsAsync.hasValue)
            const SkeletonTileList()
          else if (notificationsAsync.hasError && !notificationsAsync.hasValue)
            BlockErrorCard(
              message: errorMessage(l10n, notificationsAsync.error!),
              onRetry: () => ref.invalidate(notificationsProvider(false)),
            )
          else if (visibleItems.isEmpty)
            EmptyState(message: l10n.parentNoEvents)
          else
            for (var i = 0; i < visibleItems.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.s2),
              NotificationRow(
                notification: visibleItems[i],
                onTap: () => _markRead(context, ref, visibleItems[i]),
              ),
            ],
        ],
      ),
    );
  }
}
