import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toggle_keys.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_picked_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key_row.dart';

/// Canvas sheet "Поля и переключатели": fields, a select, the filter bar, segment, day keys, switch, stepper,
/// journal keys.
class KitControlsSection extends StatefulWidget {
  const KitControlsSection({super.key});

  @override
  State<KitControlsSection> createState() => _KitControlsSectionState();
}

class _KitControlsSectionState extends State<KitControlsSection> {
  final _plain = TextEditingController();
  final _filled = TextEditingController(text: 'Present Perfect');
  final _error = TextEditingController(text: '12');
  String _segment = 'day';
  bool _switch = true;
  int _bonus = 2;
  double? _grade = 8;
  AttendanceStatus? _status = AttendanceStatus.present;
  int? _course;
  String? _level;
  bool _onlyOne = true;
  Set<int> _days = {1, 3, 5};

  @override
  void dispose() {
    _plain.dispose();
    _filled.dispose();
    _error.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return KitSection(
      title: 'Fields and switches',
      children: [
        AppTextField(controller: _plain, label: 'Plain', hint: 'Lesson topic…'),
        AppTextField(controller: _filled, label: 'Focus me'),
        const AppFormHint('AppFormHint: what the field above will do'),
        Form(
          autovalidateMode: AutovalidateMode.always,
          child: AppTextField(
            controller: _error,
            label: 'With error',
            keyboardType: TextInputType.number,
            validator: (value) =>
                (int.tryParse(value ?? '') ?? 0) > 10 ? 'Grade 0 to 10' : null,
          ),
        ),
        AppSelect<int>(
          label: 'Select (a long list can be searched)',
          labelAbove: true,
          hint: 'Pick one',
          clearLabel: 'All',
          options: [
            for (var i = 1; i <= 12; i++)
              AppSelectOption(value: i, label: 'Course $i'),
          ],
          value: _course,
          onChanged: (value) => setState(() => _course = value),
        ),
        Text('Filter bar', style: textTheme.labelMedium),
        AppFilterBar(
          inset: false,
          searchHint: 'Search by name',
          onSearch: (_) {},
          onReset: _level == null ? null : () => setState(() => _level = null),
          chips: [
            FilterOptionChip<String>(
              title: 'Level',
              value: _level,
              options: const [
                FilterOption(value: 'a1', label: 'Beginner'),
                FilterOption(
                  value: 'b1',
                  label: 'Intermediate',
                  caption: 'With a caption',
                ),
              ],
              onChanged: (value) => setState(() => _level = value),
            ),
            if (_onlyOne)
              FilterPickedChip(
                label: 'Only this student',
                onClear: () => setState(() => _onlyOne = false),
              ),
            FilterOptionChip<int>(
              title: 'Course',
              value: null,
              options: const [],
              onChanged: (_) {},
            ),
          ],
        ),
        Text('Day keys', style: textTheme.labelMedium),
        AppToggleKeys<int>(
          options: [
            for (final (i, day) in const [
              'Mo',
              'Tu',
              'We',
              'Th',
              'Fr',
              'Sa',
              'Su',
            ].indexed)
              AppSelectOption(value: i + 1, label: day),
          ],
          value: _days,
          onChanged: (value) => setState(() => _days = value),
        ),
        AppSegmented<String>(
          segments: const [
            AppSegment(value: 'day', label: 'Day'),
            AppSegment(value: 'month', label: 'Month'),
          ],
          selected: _segment,
          onChanged: (value) => setState(() => _segment = value),
        ),
        Row(
          children: [
            Expanded(child: Text('Switch', style: textTheme.labelMedium)),
            AppSwitch(
              value: _switch,
              onChanged: (value) => setState(() => _switch = value),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text('Stepper', style: textTheme.labelMedium)),
            AppStepper(
              value: _bonus,
              max: 10,
              onChanged: (value) => setState(() => _bonus = value),
            ),
          ],
        ),
        // The figure rolls up and down with the stepper above.
        MetricCard(
          label: 'MetricCard · rolling',
          value: formatTjs(_bonus * 1500),
        ),
        Row(
          children: [
            Expanded(
              child: Text('Grade stepper', style: textTheme.labelMedium),
            ),
            GradeStepper(
              value: _grade,
              max: 10,
              step: 1,
              onChanged: (value) => setState(() => _grade = value),
              onRejected: () {},
              semanticLabel: 'Grade',
              decreaseLabel: 'Less',
              increaseLabel: 'More',
            ),
          ],
        ),
        Text('Journal keys · 44', style: textTheme.labelMedium),
        StatusKeyRow(
          value: _status,
          onChanged: (value) => setState(() => _status = value),
        ),
        StatusKeyRow(
          value: _status,
          labeled: true,
          onChanged: (value) => setState(() => _status = value),
        ),
      ],
    );
  }
}
