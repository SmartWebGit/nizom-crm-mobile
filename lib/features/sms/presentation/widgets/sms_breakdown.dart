import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/proportion_bars.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// One line of an [SmsBreakdown]: an event or a source and its counters.
typedef SmsBreakdownRow = ({String label, SmsCounters counters});

/// The period's SMS split by event or by source: how many each has, a bar to compare them by, and
/// under it what became of them (only what there is).
class SmsBreakdown extends StatelessWidget {
  const SmsBreakdown({super.key, required this.rows});

  final List<SmsBreakdownRow> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final max = rows.fold<int>(
      0,
      (max, row) => row.counters.total > max ? row.counters.total : max,
    );
    return ProportionBars(
      lines: [
        for (final (:label, :counters) in rows)
          ProportionLine(
            label: label,
            value: '${counters.total}',
            bars: [
              (
                fraction: ProportionBars.share(counters.total, max),
                tone: AppTone.info,
              ),
            ],
            note: _note(l10n, counters),
          ),
      ],
    );
  }

  static String _note(AppLocalizations l10n, SmsCounters counters) =>
      [
            (l10n.smsSummaryDelivered, counters.delivered),
            (l10n.smsDeliveryUndelivered, counters.undelivered),
            (l10n.smsStatusQueued, counters.queued),
            (l10n.smsSummaryFailed, counters.failed),
            (l10n.smsStatusBlocked, counters.blocked),
            (l10n.smsStatusSkipped, counters.skipped),
            (l10n.smsSummaryCharged, counters.chargedParts),
          ]
          .where((part) => part.$2 > 0)
          .map((part) => '${part.$1}: ${part.$2}')
          .join(' · ');
}
