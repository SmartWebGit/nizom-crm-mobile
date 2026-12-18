import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_picker_field.dart';

/// "Quiet hours" with a switch and two times; off — no quiet hours (both `null`).
class SmsQuietHoursField extends StatelessWidget {
  const SmsQuietHoursField({
    super.key,
    required this.from,
    required this.to,
    required this.onChanged,
    this.enabled = true,
  });

  final TimeOfDay? from;
  final TimeOfDay? to;
  final void Function(TimeOfDay? from, TimeOfDay? to) onChanged;
  final bool enabled;

  static const _defaultFrom = TimeOfDay(hour: 21, minute: 0);
  static const _defaultTo = TimeOfDay(hour: 8, minute: 0);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final on = from != null && to != null;
    final same = on && from == to;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                on ? l10n.smsLimitsQuiet : l10n.smsLimitsNone,
                style: theme.textTheme.titleSmall,
              ),
            ),
            AppSwitch(
              value: on,
              onChanged: enabled
                  ? (value) => value
                        ? onChanged(_defaultFrom, _defaultTo)
                        : onChanged(null, null)
                  : null,
            ),
          ],
        ),
        Text(
          l10n.smsLimitsQuietHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (on) ...[
          const SizedBox(height: AppSpacing.s2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTimePickerField(
                  label: l10n.smsLimitsQuietFrom,
                  value: from,
                  enabled: enabled,
                  errorText: same ? l10n.smsLimitsQuietSame : null,
                  onChanged: (time) => onChanged(time, to),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: AppTimePickerField(
                  label: l10n.smsLimitsQuietTo,
                  value: to,
                  enabled: enabled,
                  onChanged: (time) => onChanged(from, time),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
