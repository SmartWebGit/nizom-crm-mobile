import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key_row.dart';

/// Canvas sheet "Поля и переключатели": fields, segment, switch, stepper, journal keys.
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
            Switch(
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
