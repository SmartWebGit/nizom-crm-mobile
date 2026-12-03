import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// The sheet: title, hour and minute wheels, "Done". Closing it any other way keeps the old value.
class AppTimeWheelSheet extends StatefulWidget {
  const AppTimeWheelSheet({
    super.key,
    required this.title,
    required this.initial,
  });

  final String title;
  final TimeOfDay initial;

  @override
  State<AppTimeWheelSheet> createState() => _TimeWheelSheetState();
}

class _TimeWheelSheetState extends State<AppTimeWheelSheet> {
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
              icon: LucideIcons.check,
              onPressed: () => Navigator.of(context).pop(_time),
            ),
          ],
        ),
      ),
    );
  }
}
