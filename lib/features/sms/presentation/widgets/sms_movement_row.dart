import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_balance_movement.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One movement of the SMS balance: what it was, when, why and who, and how many SMS came or went.
class SmsMovementRow extends StatelessWidget {
  const SmsMovementRow({super.key, required this.movement, this.onTap});

  final SmsBalanceMovement movement;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final delta = movement.delta;
    final when = movement.createdAt;
    return AppTile(
      title: movement.type?.label(l10n) ?? l10n.smsSummaryOther,
      subtitle: [
        if (when != null) formatDateTime(when),
        ?movement.byName,
        ?movement.comment,
      ].join(' · '),
      trailing: Text(
        delta < 0 ? '−${-delta}' : '+$delta',
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: delta < 0 ? null : colors.successText),
      ),
      onTap: onTap,
    );
  }
}
