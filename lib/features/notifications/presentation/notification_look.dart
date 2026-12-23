import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_category.dart';

/// The tile of a notification: by its kind where the kind says more, else by its section.
(IconData, AppTone) notificationLook(AppNotification notification) {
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
    NotificationTypes.unmarkedReminder || NotificationTypes.unmarkedDigest => (
      LucideIcons.clipboardCheck,
      AppTone.warning,
    ),
    NotificationTypes.mentorAssigned => (LucideIcons.users, AppTone.success),
    NotificationTypes.mentorRemoved => (LucideIcons.users, AppTone.warning),
    NotificationTypes.moneyRefunded => (LucideIcons.undo2, AppTone.warning),
    NotificationTypes.paymentReversed => (LucideIcons.rotateCcw, AppTone.error),
    NotificationTypes.newComplaint => (
      LucideIcons.messageSquareWarning,
      AppTone.error,
    ),
    NotificationTypes.cashDigest => (LucideIcons.calendarCheck, AppTone.info),
    NotificationTypes.payrollFine => (LucideIcons.banknote, AppTone.warning),
    NotificationTypes.payrollPaid => (LucideIcons.banknote, AppTone.success),
    NotificationTypes.candidateCreated => (LucideIcons.userPlus, AppTone.info),
    NotificationTypes.printFailed => (LucideIcons.printer, AppTone.error),
    NotificationTypes.printerOffline => (LucideIcons.printer, AppTone.warning),
    NotificationTypes.smsBalanceLow => (
      LucideIcons.messageSquare,
      AppTone.warning,
    ),
    NotificationTypes.subscriptionGrace => (
      LucideIcons.creditCard,
      AppTone.warning,
    ),
    NotificationTypes.subscriptionReadOnly => (
      LucideIcons.creditCard,
      AppTone.error,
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
