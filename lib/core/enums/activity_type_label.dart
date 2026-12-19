import 'package:nizom_crm_mobile/core/enums/activity_type.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The name of a feed kind in the filter.
extension ActivityTypeLabel on ActivityType {
  String label(AppLocalizations l10n) => switch (this) {
    ActivityType.walletTopUp => l10n.activityTypeWalletTopUp,
    ActivityType.chargeFailed => l10n.activityTypeChargeFailed,
    ActivityType.transactionReversed => l10n.activityTypeReversed,
    ActivityType.discountAssigned => l10n.activityTypeDiscount,
    ActivityType.studentAdded => l10n.activityTypeStudentAdded,
    ActivityType.studentRemoved => l10n.activityTypeStudentRemoved,
    ActivityType.studentTransferred => l10n.activityTypeStudentTransferred,
    ActivityType.groupCreated => l10n.activityTypeGroupCreated,
    ActivityType.lessonCancelled => l10n.activityTypeLessonCancelled,
  };
}
