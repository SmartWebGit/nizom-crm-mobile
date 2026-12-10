import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_category.dart';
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
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (IconData icon, AppTone tone) = _look(notification);
    final unread = !notification.isRead;
    final toneColors = _squareColors(colors, tone, unread: unread);
    final when = notification.createdAt;
    final meta = [
      if (when != null)
        '${formatDayGroup(l10n, when)}, ${formatTime('${when.hour}:${when.minute.toString().padLeft(2, '0')}')}',
      ?notification.centerName,
    ].join(' · ');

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
                  notification.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                if (notification.body.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s1 / 2),
                  Text(
                    notification.body,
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

/// The tile of a notification: by its kind where the kind says more, else by its section.
(IconData, AppTone) _look(AppNotification notification) {
  return switch (notification.type) {
    NotificationTypes.transferredIn ||
    NotificationTypes.studentEnrolled ||
    NotificationTypes.studentsAdded => (LucideIcons.userPlus, AppTone.success),
    NotificationTypes.transferredOut ||
    NotificationTypes.studentLeft => (LucideIcons.userMinus, AppTone.warning),
    NotificationTypes.betweenOwnGroups ||
    NotificationTypes.studentGroupTransferred => (
      LucideIcons.arrowLeftRight,
      AppTone.info,
    ),
    NotificationTypes.lessonCancelled ||
    NotificationTypes.studentLessonCancelled => (
      LucideIcons.calendarX,
      AppTone.error,
    ),
    NotificationTypes.studentWalletTopUp ||
    NotificationTypes.studentWalletRefunded => (
      LucideIcons.banknote,
      AppTone.success,
    ),
    NotificationTypes.studentWalletCharged => (
      LucideIcons.graduationCap,
      AppTone.info,
    ),
    NotificationTypes.studentPaymentReversed => (
      LucideIcons.undo2,
      AppTone.warning,
    ),
    NotificationTypes.studentInsufficientFunds => (
      LucideIcons.wallet,
      AppTone.error,
    ),
    NotificationTypes.substitutionAssigned ||
    NotificationTypes.studentAdHocLessonAdded ||
    NotificationTypes.adHocLessonAdded => (
      LucideIcons.calendarPlus,
      AppTone.info,
    ),
    NotificationTypes.substitutionRemoved => (
      LucideIcons.calendarMinus,
      AppTone.warning,
    ),
    NotificationTypes.scheduleChanged ||
    NotificationTypes.studentScheduleChanged => (
      LucideIcons.calendarClock,
      AppTone.info,
    ),
    NotificationTypes.studentGroupStarted => (
      LucideIcons.play,
      AppTone.success,
    ),
    NotificationTypes.studentGroupCompleted => (
      LucideIcons.flag,
      AppTone.neutral,
    ),
    NotificationTypes.studentDiscountChanged => (
      LucideIcons.badgePercent,
      AppTone.success,
    ),
    NotificationTypes.unmarkedReminder => (
      LucideIcons.clipboardCheck,
      AppTone.warning,
    ),
    _ => switch (notification.category) {
      NotificationCategory.tasks => (LucideIcons.listTodo, AppTone.info),
      NotificationCategory.academic => (
        LucideIcons.graduationCap,
        AppTone.info,
      ),
      NotificationCategory.payroll => (LucideIcons.wallet, AppTone.success),
      NotificationCategory.payments || NotificationCategory.cashControl => (
        LucideIcons.banknote,
        notification.isHigh ? AppTone.error : AppTone.warning,
      ),
      NotificationCategory.crm => (LucideIcons.userRoundPlus, AppTone.info),
      NotificationCategory.system => (
        LucideIcons.bell,
        notification.isHigh ? AppTone.error : AppTone.neutral,
      ),
    },
  };
}
