import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/subscription/domain/subscription_status.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';

/// The branch's subscription in full: the state, the dates, the students and the SMS.
class SubscriptionSheet extends StatelessWidget {
  const SubscriptionSheet({super.key, required this.status});

  final SubscriptionStatus status;

  static Future<void> show(BuildContext context, SubscriptionStatus status) =>
      showAppSheet<void>(
        context,
        builder: (_) => SubscriptionSheet(status: status),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final expiresAt = status.expiresAt;
    final graceUntil = status.graceUntil;
    final capacity = status.studentCapacity;
    const gap = SizedBox(height: AppSpacing.s3);
    return AppSheetFrame(
      title: l10n.subscriptionSheetTitle,
      subtitle: status.isReadOnly
          ? l10n.subscriptionStateReadOnly
          : status.isGrace
          ? l10n.subscriptionStateGrace
          : l10n.subscriptionStateActive,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (expiresAt != null) ...[
            InfoItem(
              label: l10n.subscriptionExpiresAt,
              value: formatDate(expiresAt),
            ),
            gap,
          ],
          if ((status.isGrace || status.isReadOnly) && graceUntil != null) ...[
            InfoItem(
              label: l10n.subscriptionGraceUntil,
              value: formatDate(graceUntil),
            ),
            gap,
          ],
          InfoItem(
            label: l10n.subscriptionStudents,
            value: capacity > 0
                ? l10n.subscriptionOfLimit(status.studentsUsed, capacity)
                : '${status.studentsUsed}',
          ),
          if (status.studentLimitReached) ...[
            const SizedBox(height: AppSpacing.s2),
            AppErrorPlate(
              message: l10n.subscriptionAlertStudentLimit(
                status.studentsUsed,
                capacity,
              ),
            ),
          ],
          gap,
          InfoItem(
            label: l10n.subscriptionSmsBalance,
            value: '${status.smsBalance}',
          ),
          gap,
          Text(
            l10n.subscriptionContact,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
