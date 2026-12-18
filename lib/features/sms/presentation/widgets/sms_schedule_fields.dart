import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_picker_field.dart';

/// "Send later": a switch, then the day and the time by Dushanbe (up to 30 days ahead, as the
/// server allows). Off — the campaign goes right away.
class SmsScheduleFields extends StatelessWidget {
  const SmsScheduleFields({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  /// A wall-clock moment of Dushanbe; `null` — right away.
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool enabled;

  static const _maxDaysAhead = 30;

  DateTime _withDay(DateTime at, DateTime day) =>
      DateTime(day.year, day.month, day.day, at.hour, at.minute);

  DateTime _withTime(DateTime at, TimeOfDay time) =>
      DateTime(at.year, at.month, at.day, time.hour, time.minute);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = value;
    final now = dushanbeNow();
    final today = DateTime(now.year, now.month, now.day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.smsComposeLater)),
            AppSwitch(
              value: at != null,
              onChanged: enabled
                  ? (on) => onChanged(
                      on ? DateTime(now.year, now.month, now.day + 1, 9) : null,
                    )
                  : null,
            ),
          ],
        ),
        if (at != null) ...[
          const SizedBox(height: AppSpacing.s2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppDatePickerField(
                  label: l10n.smsComposeDate,
                  value: DateTime(at.year, at.month, at.day),
                  minDate: today,
                  maxDate: today.add(const Duration(days: _maxDaysAhead)),
                  enabled: enabled,
                  onChanged: (day) => onChanged(_withDay(at, day)),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: AppTimePickerField(
                  label: l10n.smsComposeTime,
                  value: TimeOfDay(hour: at.hour, minute: at.minute),
                  enabled: enabled,
                  onChanged: (time) => onChanged(_withTime(at, time)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
