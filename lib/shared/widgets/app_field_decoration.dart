import 'package:material_ui/material_ui.dart';

/// Decoration of the app's form fields. The look (white face, 1.5 px border, blue on focus, pink on
/// error) comes from `inputDecorationTheme` in `AppTheme`; this only adds the label (or none, when
/// the label is printed above the field by `AppLabeledField`), hint, error and suffix.
///
/// Used by `AppSelect` and the picker fields.
InputDecoration appFieldDecoration(
  BuildContext context, {
  String? label,
  String? hint,
  String? errorText,
  Widget? suffixIcon,
  bool enabled = true,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    errorText: errorText,
    suffixIcon: suffixIcon,
    enabled: enabled,
  );
}
