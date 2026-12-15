import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// A text filter (search by name, phone...): what is typed goes as it is; empty is "any".
class ReportTextFilterField extends StatefulWidget {
  const ReportTextFilterField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final ValueChanged<String> onChanged;

  @override
  State<ReportTextFilterField> createState() => _ReportTextFilterFieldState();
}

class _ReportTextFilterFieldState extends State<ReportTextFilterField> {
  late final _controller = TextEditingController(text: widget.value ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: _controller,
    label: widget.label,
    textInputAction: TextInputAction.done,
    onChanged: widget.onChanged,
  );
}
