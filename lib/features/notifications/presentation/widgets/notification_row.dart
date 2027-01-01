import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/notification_look.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One notification (DESIGN.md, "Уведомления"): a tile by kind (came in — green, left — amber,
/// a cancelled lesson — red, …; others by section), the title in two lines, the text,
/// "Сегодня, 09:12 · центр". Unread: the "selected" row with a blue dot.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.notification,
    required this.onTap,
    this.showCenter = true,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  /// Names the branch: needed only when the list mixes several of them.
  final bool showCenter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (IconData icon, AppTone tone) = notificationLook(notification);
    final unread = !notification.isRead;
    final toneColors = _squareColors(colors, tone, unread: unread);
    final when = notification.createdAt;
    final meta = [
      if (when != null)
        '${formatDayGroup(l10n, when)}, ${formatTime('${when.hour}:${when.minute.toString().padLeft(2, '0')}')}',
      if (showCenter) ?notification.centerName,
    ].join(' · ');

    final title = sanitizeBackendText(notification.title);
    final body = sanitizeBackendText(notification.body);

    return AppTile.custom(
      onTap: onTap,
      state: unread ? TileState.selected : TileState.normal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconSquare(
            icon: icon,
            background: toneColors.background,
            foreground: toneColors.foreground,
            // An edge of the same color: the square keeps the height of a key.
            edge: toneColors.background,
            size: AppIconSquareSize.large,
          ),
          const SizedBox(width: AppSpacing.s2h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isEmpty ? notification.title : title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s1 / 2),
                  Text(
                    body,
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

/// Background and icon color of the square at the start of the row.
///
/// An unread row is drawn "selected": its face is `colors.primarySoft`. The info tone's soft
/// background (`colors.infoSoft`) is the same blue, so on an unread row an info square
/// (a group, a schedule, a substitution) would melt into the card. There it takes the plain
/// card color instead; every other square keeps its tone.
ToneColors _squareColors(
  AppColors colors,
  AppTone tone, {
  required bool unread,
}) {
  final soft = colors.soft(tone);
  if (unread && tone == AppTone.info) {
    return ToneColors(colors.card, soft.foreground);
  }
  return soft;
}
