import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/domain/password_reset_rules.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_field_decoration.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';

/// Field for the 6-digit code from the SMS, label above: digits only, no more than six, centered
/// and spaced out.
/// The one-time-code autofill hint lets the keyboard offer the code straight from the SMS.
///
/// It is built on `appFieldDecoration` and not on `AppTextField`, which has no input formatters;
/// the shared widget is left alone for one screen.
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.validator,
    this.enabled = true,
    this.onSubmitted,
    this.onChanged,
    this.autovalidateMode,
    this.focusNode,
  });

  final TextEditingController controller;
  final String label;

  /// Placeholder inside the empty field.
  final String hint;
  final FormFieldValidator<String> validator;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final AutovalidateMode? autovalidateMode;
  final FocusNode? focusNode;

  @override
  OtpCodeFieldState createState() => OtpCodeFieldState();
}

class OtpCodeFieldState extends State<OtpCodeField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );

  late final Animation<double> _shakeAnimation = TweenSequence<double>(
    [
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: -2.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -2.0, end: 0.0), weight: 1),
    ],
  ).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut));

  /// Performs a smooth horizontal shake animation on validation or API error.
  void shake() {
    if (mounted) {
      _shakeController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final dx = _shakeAnimation.value;
        if (dx == 0.0) return child!;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        enabled: widget.enabled,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        textAlign: TextAlign.center,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(PasswordResetRules.otpLength),
        ],
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(letterSpacing: AppSpacing.s2),
        validator: widget.validator,
        onChanged: widget.onChanged,
        autovalidateMode: widget.autovalidateMode,
        onFieldSubmitted: widget.onSubmitted,
        decoration: appFieldDecoration(
          context,
          hint: widget.hint,
          enabled: widget.enabled,
        ),
      ),
    );
    return AppLabeledField(
      label: widget.label,
      enabled: widget.enabled,
      child: field,
    );
  }
}
