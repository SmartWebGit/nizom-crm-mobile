import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_picker_field.dart';

/// The lesson time of the group form: start and end side by side. The end is checked against the
/// start as soon as both are set; an empty one is pointed out once the form was sent ([missing]).
class GroupTimeRow extends StatelessWidget {
  const GroupTimeRow({
    super.key,
    required this.start,
    required this.end,
    required this.onStart,
    required this.onEnd,
    this.missing = false,
    this.enabled = true,
  });

  final TimeOfDay? start;
  final TimeOfDay? end;
  final ValueChanged<TimeOfDay> onStart;
  final ValueChanged<TimeOfDay> onEnd;
  final bool missing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final from = start;
    final to = end;
    final endError =
        from != null && to != null && !GroupFormRules.endsAfterStart(from, to)
        ? l10n.groupFormEndBeforeStart
        : missing && to == null
        ? l10n.groupFormTimeMissing
        : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppTimePickerField(
            label: l10n.groupFormStart,
            hint: '09:00',
            value: from,
            enabled: enabled,
            onChanged: onStart,
            errorText: missing && from == null
                ? l10n.groupFormTimeMissing
                : null,
          ),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: AppTimePickerField(
            label: l10n.groupFormEnd,
            hint: '10:30',
            value: to,
            enabled: enabled,
            // The usual lesson is an hour and a half: start the wheels there.
            initialTime: from == null
                ? const TimeOfDay(hour: 10, minute: 30)
                : TimeOfDay(
                    hour: (from.hour + 1 + (from.minute + 30) ~/ 60) % 24,
                    minute: (from.minute + 30) % 60,
                  ),
            onChanged: onEnd,
            errorText: endError,
          ),
        ),
      ],
    );
  }
}
