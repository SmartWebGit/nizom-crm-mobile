import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_wheel_sheet.dart';

/// Field that picks a time of day. Shows it as `HH:mm` (24 hours, however the phone is set up) and
/// on tap opens a bottom sheet with two scroll wheels (hours, minutes) and a "Done" button: easier
/// with a thumb than the round clock dial.
///
/// The widget holds no state: the caller keeps [value] and updates it in [onChanged]. Send the
/// picked time to the API with `formatTime(time)`.
class AppTimePickerField extends StatelessWidget {
  const AppTimePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.initialTime = const TimeOfDay(hour: 9, minute: 0),
    this.hint,
    this.errorText,
    this.enabled = true,
  });

  final String label;

  /// The picked time, or `null` when nothing is picked.
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay> onChanged;

  /// What the wheels show first when [value] is empty.
  final TimeOfDay initialTime;
  final String? hint;
  final String? errorText;
  final bool enabled;

  Future<void> _open(BuildContext context) async {
    final picked = await showAppSheet<TimeOfDay>(
      context,
      builder: (_) =>
          AppTimeWheelSheet(title: label, initial: value ?? initialTime),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return AppPickerField(
      label: label,
      icon: LucideIcons.clock,
      text: value == null ? null : formatTime(value),
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      onTap: () => _open(context),
    );
  }
}
