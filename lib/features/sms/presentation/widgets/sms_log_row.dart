import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One SMS of the log: who got it, the event and the time, the text, its status and delivery.
class SmsLogRow extends StatelessWidget {
  const SmsLogRow({super.key, required this.log, this.onTap});

  final SmsLog log;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final delivery = log.deliveryStatus;
    return AppTile(
      title: log.recipient(l10n),
      subtitle: [
        [?log.event?.label(l10n), formatDateTime(log.createdAt)].join(' · '),
        log.text,
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 3,
      bottom: Wrap(
        spacing: AppSpacing.s1h,
        runSpacing: AppSpacing.s1h,
        children: [
          StatusBadge(label: log.status.label(l10n), tone: log.status.tone),
          if (delivery != null)
            StatusBadge(
              label: delivery.label(l10n),
              tone: delivery.tone,
              icon: delivery.icon,
            ),
        ],
      ),
      onTap: onTap,
    );
  }
}
