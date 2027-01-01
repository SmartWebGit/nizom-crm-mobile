import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_shake.dart';

/// Text field of the tactile kit (DESIGN.md, "Поле ввода"): label 13/700 above the field, a 46 high
/// white face with a 1.5 px border, a blue border and a soft 3 px ring on focus, a pink face and red
/// border on error (the error text sits under the field). With [labelAbove] `false` the label
/// floats inside instead. With [obscure] it gets a show/hide toggle. One line by default;
/// [minLines] / [maxLines] make a multiline field that grows with its text.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onSubmitted,
    this.autofillHints,
    this.prefixIcon,
    this.enabled = true,
    this.hasError = false,
    this.labelAbove = true,
    this.onChanged,
    this.autovalidateMode,
    this.focusNode,
    this.inputFormatters,
    this.minLines,
    this.maxLines = 1,
  }) : assert(
         !obscure || maxLines == 1,
         'A hidden (password) field is always one line',
       );

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final IconData? prefixIcon;
  final bool enabled;

  /// Paints the field as rejected (red frame and icon) without any text of its own: for an error
  /// that comes from the server, which a `validator` cannot know. Clear it when the user edits.
  final bool hasError;

  /// `true` (default): the label sits above the field and stays there; [hint] is the placeholder.
  /// `false`: the label is inside and floats onto the border when the field is focused or filled.
  final bool labelAbove;

  final ValueChanged<String>? onChanged;
  final AutovalidateMode? autovalidateMode;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;

  /// Height of the field in lines when it is empty. `null`: [maxLines] decides (one line).
  final int? minLines;

  /// The field grows with its text up to this many lines, then scrolls inside. `null`: no limit.
  /// A hidden (`obscure`) field is always one line.
  final int? maxLines;

  @override
  AppTextFieldState createState() => AppTextFieldState();
}

class AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscure;
  FocusNode? _internalFocusNode;
  bool _isFocused = false;
  bool _validatorHasError = false;
  final _shakeKey = GlobalKey<AppShakeState>();

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  /// Shakes the field sideways on a validation or server error.
  void shake() => _shakeKey.currentState?.shake();

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_onFocusChange);
    _isFocused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _onFocusChange,
      );
      _effectiveFocusNode.addListener(_onFocusChange);
      _isFocused = _effectiveFocusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChange);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_isFocused != _effectiveFocusNode.hasFocus) {
      setState(() => _isFocused = _effectiveFocusNode.hasFocus);
    }
  }

  String? _runValidator(String? value) {
    final result = widget.validator?.call(value);
    final nextError = result != null && result.isNotEmpty;
    if (nextError != _validatorHasError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _validatorHasError != nextError) {
          setState(() => _validatorHasError = nextError);
        }
      });
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    final serverError = widget.hasError;
    final showErrorTone = serverError || _validatorHasError;
    final l10n = widget.obscure ? AppLocalizations.of(context) : null;
    final field = AppShake(
      key: _shakeKey,
      child: TextFormField(
        controller: widget.controller,
        focusNode: _effectiveFocusNode,
        enabled: widget.enabled,
        obscureText: _hidden,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        validator: widget.validator == null ? null : _runValidator,
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onSubmitted,
        autofillHints: widget.autofillHints,
        autovalidateMode: widget.autovalidateMode,
        inputFormatters: widget.inputFormatters,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        decoration: InputDecoration(
          labelText: widget.labelAbove ? null : widget.label,
          hintText: widget.hint,
          prefixIcon: widget.prefixIcon == null
              ? null
              : TweenAnimationBuilder<Color?>(
                  tween: ColorTween(
                    end: showErrorTone
                        ? colors.errorText
                        : (_isFocused
                              ? scheme.primary
                              : scheme.onSurfaceVariant),
                  ),
                  duration: AppMotion.resolve(context, AppMotion.micro),
                  curve: AppMotion.standard,
                  builder: (context, color, _) {
                    return Icon(widget.prefixIcon, color: color);
                  },
                ),
          suffixIcon: widget.obscure
              ? IconButton(
                  tooltip: l10n == null
                      ? null
                      : (_hidden ? l10n.passwordShow : l10n.passwordHide),
                  icon: AnimatedSwitcher(
                    duration: AppMotion.resolve(context, AppMotion.micro),
                    switchInCurve: AppMotion.enter,
                    switchOutCurve: AppMotion.exitReverse,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(
                            begin: 0.9,
                            end: 1.0,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: Icon(
                      _hidden ? LucideIcons.eye : LucideIcons.eyeOff,
                      key: ValueKey<bool>(_hidden),
                    ),
                  ),
                  onPressed: () {
                    AppHaptics.tick();
                    setState(() => _hidden = !_hidden);
                  },
                )
              : null,
          // A server error without text: paint the field as rejected through the theme's borders.
          fillColor: serverError ? colors.fieldErrorFill : null,
          enabledBorder: serverError ? _errorBorder(colors) : null,
          focusedBorder: serverError ? _errorBorder(colors) : null,
        ),
      ),
    );

    // The soft focus ring of the kit: 3 px of the accent at 15% around the field.
    final ringed = AnimatedContainer(
      duration: AppMotion.resolve(context, AppMotion.micro),
      curve: AppMotion.standard,
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdBorder,
        boxShadow: [
          if (_isFocused && !showErrorTone)
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.15),
              spreadRadius: 3,
            ),
        ],
      ),
      child: field,
    );

    if (!widget.labelAbove) return ringed;
    return AppLabeledField(
      label: widget.label,
      enabled: widget.enabled,
      child: ringed,
    );
  }

  static OutlineInputBorder _errorBorder(AppColors colors) =>
      OutlineInputBorder(
        borderRadius: AppRadius.mdBorder,
        borderSide: BorderSide(
          color: colors.fieldErrorBorder,
          width: AppSizes.border,
        ),
      );
}
