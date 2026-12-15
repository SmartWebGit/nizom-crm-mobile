import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';

/// "SMS balance: 1 240 · enough for about 12 days", and a warning when it runs low or SMS were
/// blocked for want of it.
class SmsBalanceLine extends StatelessWidget {
  const SmsBalanceLine({super.key, required this.balance, this.blocked = 0});

  final SmsBalance balance;
  final int blocked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final days = balance.estimatedDaysLeft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [
            '${l10n.smsSummaryBalance}: ${balance.balance}',
            if (days != null) l10n.smsSummaryDaysLeft(days),
          ].join(' · '),
          style: theme.textTheme.bodyMedium,
        ),
        if (blocked > 0) ...[
          const SizedBox(height: AppSpacing.s2),
          SmsNote(
            icon: LucideIcons.ban,
            tone: AppTone.error,
            text: l10n.smsSummaryBlocked(blocked),
          ),
        ] else if (balance.isLow) ...[
          const SizedBox(height: AppSpacing.s2),
          SmsNote(icon: LucideIcons.triangleAlert, text: l10n.smsSummaryLow),
        ],
      ],
    );
  }
}
