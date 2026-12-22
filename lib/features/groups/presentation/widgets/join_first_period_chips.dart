import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// "In full / for the lessons left" for the current period of the group joined, each pill with its
/// sum when it is known.
class JoinFirstPeriodChips extends StatelessWidget {
  const JoinFirstPeriodChips({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.fullAmount,
    this.lessonsAmount,
    this.enabled = true,
  });

  /// The question over the pills.
  final String label;
  final num? fullAmount;
  final num? lessonsAmount;

  final FirstPeriod? value;
  final ValueChanged<FirstPeriod> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String withSum(String text, num? sum) =>
        sum == null ? text : '$text · ${formatTjs(sum)}';
    return AppChoiceChips<FirstPeriod>(
      label: label,
      options: [
        AppSelectOption(
          value: FirstPeriod.full,
          label: withSum(l10n.groupFirstPeriodFull, fullAmount),
        ),
        AppSelectOption(
          value: FirstPeriod.lessons,
          label: withSum(l10n.groupFirstPeriodLessons, lessonsAmount),
        ),
      ],
      value: value,
      enabled: enabled,
      onChanged: onChanged,
    );
  }
}
