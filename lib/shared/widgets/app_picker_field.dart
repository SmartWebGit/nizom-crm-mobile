import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_field_decoration.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_shake.dart';

/// The face of a field that opens a picker on tap (a date, a time, a list): label above, the value
/// inside, an icon on the right. It picks nothing itself: [AppDatePickerField],
/// [AppTimePickerField] and `AppSelect` pass [onTap] that opens their own sheet and completes when
/// it closes.
///
/// While that sheet is open the field looks focused (blue border and ring, like a text field being
/// typed into), so it is clear which field is being filled, and a second tap opens nothing. With
/// [turnIcon] the icon (a "▾") turns over while open. No Material ripple: the sheet that slides up
/// is the answer to the tap.
///
/// When [errorText] appears or changes the field shakes with the buzz and the sound of a form that
/// was not accepted; `validateForm` does it again on every "Save" while the error stays.
///
/// Empty ([text] is `null` or empty) it shows [hint] as the placeholder. With [labelAbove] off the
/// label sits inside and floats onto the border once a value is picked.
class AppPickerField extends StatefulWidget {
  const AppPickerField({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.text,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.labelAbove = true,
    this.turnIcon = false,
  });

  final String label;
  final IconData icon;

  /// What the field shows; `null` or empty means "nothing picked yet".
  final String? text;
  final String? hint;
  final String? errorText;

  /// Opens the picker and completes when it is closed. Not called while the field is disabled or
  /// its picker is already open.
  final Future<void> Function() onTap;
  final bool enabled;
  final bool labelAbove;
  final bool turnIcon;

  @override
  State<AppPickerField> createState() => AppPickerFieldState();
}

class AppPickerFieldState extends State<AppPickerField> {
  bool _open = false;
  final _shakeKey = GlobalKey<AppShakeState>();

  /// Whether the field shows an error now.
  bool get hasError => widget.errorText?.isNotEmpty ?? false;

  /// Shakes the field sideways: "this value was not accepted".
  void shake() => _shakeKey.currentState?.shake();

  @override
  void didUpdateWidget(AppPickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (hasError && widget.errorText != oldWidget.errorText) {
      shake();
      invalidFormFeedback();
    }
  }

  Future<void> _tap() async {
    if (_open) return;
    setState(() => _open = true);
    try {
      await widget.onTap();
    } finally {
      if (mounted) setState(() => _open = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = widget.enabled;
    final text = widget.text ?? '';
    final textColor = enabled
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;

    final icon = Icon(widget.icon);
    final field = AppShake(
      key: _shakeKey,
      child: Semantics(
        button: true,
        enabled: enabled,
        // Screen readers say "expanded" while the field's sheet is open.
        expanded: _open,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _tap : null,
          child: InputDecorator(
            isEmpty: text.isEmpty,
            isFocused: _open,
            decoration: appFieldDecoration(
              context,
              label: widget.labelAbove ? null : widget.label,
              hint: widget.hint,
              errorText: widget.errorText,
              enabled: enabled,
              suffixIcon: widget.turnIcon
                  ? AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      curve: AppMotion.standard,
                      child: icon,
                    )
                  : icon,
            ),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
            ),
          ),
        ),
      ),
    );

    final ringed = AnimatedContainer(
      duration: AppMotion.resolve(context, AppMotion.micro),
      curve: AppMotion.standard,
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdBorder,
        boxShadow: [
          if (_open && !hasError)
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
              spreadRadius: 3,
            ),
        ],
      ),
      child: field,
    );

    if (!widget.labelAbove) return ringed;
    return AppLabeledField(
      label: widget.label,
      enabled: enabled,
      child: ringed,
    );
  }
}
