import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';

/// "Bonus points  −  1  +" in one line of a journal sheet. The API takes 0–30.
class JournalBonusRow extends StatelessWidget {
  const JournalBonusRow({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;

  /// `null`: off (the student is absent or not marked).
  final ValueChanged<int>? onChanged;

  static const int max = 30;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.journalBonusPoints,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
        AppStepper(value: value, max: max, onChanged: onChanged),
      ],
    );
  }
}
