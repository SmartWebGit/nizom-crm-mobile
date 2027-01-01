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
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_holiday_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// The month's holidays with "Add"; an explicit trash button asks and deletes a holiday.
class TimesheetHolidaysSection extends ConsumerStatefulWidget {
  const TimesheetHolidaysSection({super.key, required this.month});

  final TimesheetMonth month;

  @override
  ConsumerState<TimesheetHolidaysSection> createState() =>
      _TimesheetHolidaysSectionState();
}

class _TimesheetHolidaysSectionState
    extends ConsumerState<TimesheetHolidaysSection> {
  int? _deletingId;

  Future<void> _delete(TimesheetHoliday holiday) async {
    if (_deletingId != null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (ref.read(isReadOnlyProvider)) {
      messenger.showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.timesheetHolidayDelete,
      message: l10n.timesheetHolidayDeleteMessage(holiday.name),
      confirmLabel: l10n.timesheetHolidayDelete,
      danger: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deletingId = holiday.id);
    try {
      await ref.read(timesheetActionsProvider).deleteHoliday(holiday.id);
      messenger.showSuccess(
        l10n.timesheetHolidayDeleted,
        event: ToastEvent.removed,
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.timesheetActionError),
      );
    } finally {
      if (mounted) setState(() => _deletingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final month = widget.month;
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.timesheetHolidaysTitle),
        gap,
        if (month.holidays.isEmpty) ...[
          Text(
            l10n.timesheetHolidaysEmpty,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          gap,
        ],
        for (final holiday in month.holidays) ...[
          AppTile(
            title: holiday.name,
            subtitle: formatDate(holiday.date),
            leading: const Icon(LucideIcons.partyPopper),
            showChevron: false,
            trailing: month.isConfirmed
                ? null
                : AppIconButton(
                    icon: LucideIcons.trash2,
                    tooltip: l10n.timesheetHolidayDelete,
                    onPressed: _deletingId == holiday.id
                        ? null
                        : () => _delete(holiday),
                  ),
          ),
          gap,
        ],
        AppButton(
          label: l10n.timesheetHolidayAdd,
          variant: AppButtonVariant.outline,
          icon: LucideIcons.plus,
          locked: ref.watch(isReadOnlyProvider),
          onPressed: month.isConfirmed
              ? null
              : () => TimesheetHolidaySheet.show(
                  context,
                  year: month.year,
                  month: month.month,
                ),
        ),
      ],
    );
  }
}
