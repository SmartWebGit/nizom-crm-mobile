import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_shake.dart';

/// Outlined text field. By default the label floats onto the border (the reference kit's field);
/// with [labelAbove] it is printed above the field and [hint] is the placeholder inside. With
/// [obscure] it gets a show/hide toggle. One line by default; [minLines] / [maxLines] make a
/// multiline field (a comment, a description) that grows with its text.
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
    this.labelAbove = false,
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

  /// `true`: the label sits above the field and stays there; [hint] is the placeholder inside.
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

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: AppRadius.mdBorder,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inputBorder = context.appColors.inputBorder;

    final hasError = widget.hasError;
    final field = AppShake(
      key: _shakeKey,
      child: TextFormField(
        controller: widget.controller,
        focusNode: _effectiveFocusNode,
        enabled: widget.enabled,
        obscureText: _hidden,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        validator: widget.validator,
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
                    end: hasError
                        ? scheme.error
                        : (_isFocused
                              ? scheme.primary
                              : scheme.onSurfaceVariant),
                  ),
                  duration: AppMotion.resolve(context, AppMotion.base),
                  curve: AppMotion.curve,
                  builder: (context, color, _) {
                    return Icon(widget.prefixIcon, color: color);
                  },
                ),
          suffixIcon: widget.obscure
              ? IconButton(
                  icon: AnimatedSwitcher(
                    duration: AppMotion.resolve(context, AppMotion.base),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(
                            begin: 0.8,
                            end: 1.0,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      key: ValueKey<bool>(_hidden),
                    ),
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s4,
          ),
          border: _border(hasError ? scheme.error : inputBorder),
          enabledBorder: _border(hasError ? scheme.error : inputBorder),
          disabledBorder: _border(scheme.outlineVariant),
          focusedBorder: hasError
              ? _border(scheme.error, width: 2)
              : _border(scheme.primary, width: 2),
          errorBorder: _border(scheme.error),
          focusedErrorBorder: _border(scheme.error, width: 2),
        ),
      ),
    );

    if (!widget.labelAbove) return field;
    return AppLabeledField(
      label: widget.label,
      enabled: widget.enabled,
      child: field,
    );
  }
}
