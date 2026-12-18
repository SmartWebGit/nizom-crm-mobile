import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// Pickers: the birthday and plain date fields (year, month, day in three taps), a date range, the period
/// stepper of a report (month and day), a stepper to hold and a sum grouped while typing.
class KitPickersSection extends StatefulWidget {
  const KitPickersSection({super.key});

  @override
  State<KitPickersSection> createState() => _KitPickersSectionState();
}

class _KitPickersSectionState extends State<KitPickersSection> {
  final _amount = TextEditingController(text: formatAmountInput(1500000));
  DateTime? _birthday;
  DateTime? _date = DateTime(2024, 3, 8);
  DateTime? _from;
  DateTime? _to;
  late DateTime _day = parseDate(dushanbeToday())!;
  late DateTime _month = DateTime(_day.year, _day.month);
  int _months = 9;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return KitSection(
      title: 'Pickers',
      children: [
        AppDatePickerField.birthday(
          label: 'Birthday (opens on years)',
          value: _birthday,
          hint: 'Optional',
          onChanged: (value) => setState(() => _birthday = value),
          onCleared: () => setState(() => _birthday = null),
        ),
        AppDatePickerField(
          label: 'Date (tap the month to jump)',
          value: _date,
          onChanged: (value) => setState(() => _date = value),
          onCleared: () => setState(() => _date = null),
        ),
        AppDateRangeField(
          label: 'Range (two taps in one calendar)',
          from: _from,
          to: _to,
          hint: 'From — to',
          onChanged: (from, to) => setState(() {
            _from = from;
            _to = to;
          }),
          onCleared: () => setState(() => _from = _to = null),
        ),
        Text('Period · month', style: textTheme.labelMedium),
        AppPeriodStepper.month(
          value: _month,
          onChanged: (value) => setState(() => _month = value),
        ),
        Text('Period · day', style: textTheme.labelMedium),
        AppPeriodStepper.day(
          value: _day,
          onChanged: (value) => setState(() => _day = value),
        ),
        Row(
          children: [
            Expanded(
              child: Text('Stepper · hold +', style: textTheme.labelMedium),
            ),
            AppStepper(
              value: _months,
              min: 1,
              max: 24,
              onChanged: (value) => setState(() => _months = value),
            ),
          ],
        ),
        AppTextField(
          controller: _amount,
          label: 'Sum, TJS',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: const [AmountInputFormatter()],
        ),
      ],
    );
  }
}
