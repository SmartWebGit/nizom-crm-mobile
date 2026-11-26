import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/mentor_notification.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// One notification (DESIGN.md, "Уведомления"): a tile by type (came in — green, left — amber,
/// moved between own groups — blue), the title in two lines, the text, "Сегодня, 09:12 · центр".
/// Unread: the "selected" row with a blue dot.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final MentorNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (IconData icon, ToneColors tone) = switch (notification.type) {
      MentorNotificationType.transferredIn => (
        Icons.person_add_alt_1_rounded,
        colors.soft(AppTone.success),
      ),
      MentorNotificationType.transferredOut => (
        Icons.person_remove_alt_1_rounded,
        colors.soft(AppTone.warning),
      ),
      MentorNotificationType.betweenOwnGroups => (
        Icons.swap_horiz_rounded,
        colors.soft(AppTone.info),
      ),
      MentorNotificationType.other => (
        Icons.notifications_none_rounded,
        colors.soft(AppTone.neutral),
      ),
    };
    final when = notification.createdAt;
    final meta = [
      if (when != null)
        '${formatDayGroup(l10n, when)}, ${formatTime('${when.hour}:${when.minute.toString().padLeft(2, '0')}')}',
      ?notification.centerName,
    ].join(' · ');
    final unread = !notification.isRead;

    return AppTile.custom(
      onTap: onTap,
      state: unread ? TileState.selected : TileState.normal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EdgePressable(
            onTap: null,
            face: tone.background,
            edge: tone.background,
            borderRadius: AppRadius.avatarBorder,
            semanticsButton: false,
            child: SizedBox.square(
              dimension: 40,
              child: Icon(icon, size: 20, color: tone.foreground),
            ),
          ),
          const SizedBox(width: AppSpacing.s2h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                if (notification.message.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s1 / 2),
                  Text(
                    notification.message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    meta,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (unread) ...[
            const SizedBox(width: AppSpacing.s2),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s1h),
              child: Container(
                width: AppSpacing.s2h,
                height: AppSpacing.s2h,
                decoration: BoxDecoration(
                  color: colors.primaryFill,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
