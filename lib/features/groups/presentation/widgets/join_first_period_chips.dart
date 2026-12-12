import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// "How is the first period paid": shown only after the server asked (`JOIN_FIRST_PERIOD_REQUIRED`:
/// the group started today, payments count from an earlier day). The whole period, or the
/// lessons from today.
class JoinFirstPeriodChips extends StatelessWidget {
  const JoinFirstPeriodChips({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final FirstPeriod? value;
  final ValueChanged<FirstPeriod> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppChoiceChips<FirstPeriod>(
      label: l10n.groupJoinFirstPeriod,
      options: [
        AppSelectOption(
          value: FirstPeriod.full,
          label: l10n.groupFirstPeriodFull,
        ),
        AppSelectOption(
          value: FirstPeriod.lessons,
          label: l10n.groupFirstPeriodLessons,
        ),
      ],
      value: value,
      enabled: enabled,
      onChanged: onChanged,
    );
  }
}
