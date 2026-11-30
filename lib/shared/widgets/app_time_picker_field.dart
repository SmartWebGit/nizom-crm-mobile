import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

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
          _TimeWheelSheet(title: label, initial: value ?? initialTime),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return AppPickerField(
      label: label,
      icon: Icons.schedule_outlined,
      text: value == null ? null : formatTime(value),
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      onTap: () => _open(context),
    );
  }
}

/// The sheet: title, hour and minute wheels, "Done". Closing it any other way keeps the old value.
class _TimeWheelSheet extends StatefulWidget {
  const _TimeWheelSheet({required this.title, required this.initial});

  final String title;
  final TimeOfDay initial;

  @override
  State<_TimeWheelSheet> createState() => _TimeWheelSheetState();
}

class _TimeWheelSheetState extends State<_TimeWheelSheet> {
  /// Five rows of the wheel are visible, the middle one is the choice.
  static const double _wheelHeight = 220;

  /// Taller rows than the iOS default (32), so a row is easy to hit.
  static const double _rowHeight = 44;

  late TimeOfDay _time = widget.initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          0,
          AppSpacing.screenH,
          AppSpacing.s4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.s3),
            SizedBox(
              height: _wheelHeight,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: theme.brightness,
                  primaryColor: context.appColors.primaryText,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: theme.textTheme.titleMedium
                        ?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: true,
                  itemExtent: _rowHeight,
                  initialDateTime: DateTime(
                    2000,
                    1,
                    1,
                    widget.initial.hour,
                    widget.initial.minute,
                  ),
                  onDateTimeChanged: (time) =>
                      _time = TimeOfDay(hour: time.hour, minute: time.minute),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: context.l10n.done,
              icon: Icons.check,
              onPressed: () => Navigator.of(context).pop(_time),
            ),
          ],
        ),
      ),
    );
  }
}
