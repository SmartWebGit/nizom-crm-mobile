import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// Round the payout to whole somoni (branches pay no dirams) or keep it exact. The pills are short
/// and the sum goes on its own line: inside a pill it would be cut off on a narrow phone.
class SalaryRoundingChoice extends StatelessWidget {
  const SalaryRoundingChoice({
    super.key,
    required this.exact,
    required this.onChanged,
  });

  final bool exact;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppChoiceChips<bool>(
      label: l10n.salaryApproveChoice,
      options: [
        AppSelectOption(value: false, label: l10n.salaryApproveRounded),
        AppSelectOption(value: true, label: l10n.salaryApproveExact),
      ],
      value: exact,
      onChanged: onChanged,
    );
  }
}
