import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// "Timesheet checked": says whether the month is checked and who checked it, and has the one button
/// that sets or takes off the mark. A checked month is read-only everywhere else.
class TimesheetConfirmCard extends ConsumerStatefulWidget {
  const TimesheetConfirmCard({super.key, required this.month});

  final TimesheetMonth month;

  @override
  ConsumerState<TimesheetConfirmCard> createState() =>
      _TimesheetConfirmCardState();
}

class _TimesheetConfirmCardState extends ConsumerState<TimesheetConfirmCard> {
  bool _busy = false;

  Future<void> _toggle() async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirm = !widget.month.isConfirmed;
    setState(() => _busy = true);
    try {
      await ref.read(timesheetActionsProvider).setConfirmed(confirm);
      messenger.showSuccess(
        confirm ? l10n.timesheetConfirmDone : l10n.timesheetUnconfirmDone,
        event: confirm ? ToastEvent.saved : ToastEvent.removed,
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.timesheetActionError),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final month = widget.month;
    final confirmed = month.isConfirmed;
    final by = month.confirmedByName;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                confirmed ? LucideIcons.circleCheck : LucideIcons.clipboardList,
                color: confirmed
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Text(
                  confirmed
                      ? l10n.timesheetConfirmedTitle
                      : l10n.timesheetNotConfirmedTitle,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s1),
          if (confirmed && by != null)
            Text(
              [
                l10n.timesheetConfirmedBy(by),
                if (month.confirmedAt case final at?) formatDate(at),
              ].join(', '),
              style: muted,
            ),
          Text(
            confirmed
                ? l10n.timesheetConfirmedHint
                : l10n.timesheetNotConfirmedHint,
            style: muted,
          ),
          const SizedBox(height: AppSpacing.s3),
          AppButton(
            label: confirmed ? l10n.timesheetUnconfirm : l10n.timesheetConfirm,
            variant: confirmed
                ? AppButtonVariant.outline
                : AppButtonVariant.primary,
            loading: _busy,
            locked: ref.watch(isReadOnlyProvider),
            onPressed: _toggle,
          ),
        ],
      ),
    );
  }
}
