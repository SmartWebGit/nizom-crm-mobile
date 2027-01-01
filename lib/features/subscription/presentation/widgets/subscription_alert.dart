import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/widgets/subscription_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A line on the staff home only when the subscription needs someone: ended (grace or read-only)
/// or few SMS left. A tap shows the details. Takes no place otherwise, and a failed load is quiet.
class SubscriptionAlert extends ConsumerWidget {
  const SubscriptionAlert({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(subscriptionStatusProvider).value;
    if (status == null || !status.needsAttention) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final severe = status.isReadOnly;
    final tone = context.appColors.soft(
      severe ? AppTone.error : AppTone.warning,
    );
    final title = severe
        ? l10n.subscriptionAlertReadOnly
        : status.isGrace
        ? l10n.subscriptionAlertGrace
        : status.studentLimitReached
        ? l10n.subscriptionAlertStudentLimit(
            status.studentsUsed,
            status.studentCapacity,
          )
        : l10n.subscriptionAlertSmsLow(status.smsBalance);
    final until = status.isGrace ? status.graceUntil : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: AppTile(
        leading: AppIconSquare(
          icon: severe ? LucideIcons.ban : LucideIcons.triangleAlert,
          background: tone.background,
          foreground: tone.foreground,
        ),
        title: title,
        titleMaxLines: 3,
        subtitle: until == null
            ? null
            : l10n.subscriptionAlertUntil(formatDate(until)),
        onTap: () => SubscriptionSheet.show(context, status),
      ),
    );
  }
}
