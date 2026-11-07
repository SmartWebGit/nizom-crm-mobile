import 'package:flutter/material.dart';

/// Status colors that the Material [ColorScheme] has no slot for. Values come from the web's
/// `global.css` (see DESIGN.md). Read them with `context.appColors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.muted,
    required this.inputBorder,
  });

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;

  /// Quiet background: skeletons, filled chips.
  final Color muted;

  /// Border of text fields (a bit darker than the card border).
  final Color inputBorder;

  static const AppColors light = AppColors(
    success: Color(0xFF16A34A),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFFD97706),
    onWarning: Color(0xFFFFFFFF),
    muted: Color(0xFFF1F5F9),
    inputBorder: Color(0xFFD1D7DF),
  );

  static const AppColors dark = AppColors(
    success: Color(0xFF22C55E),
    onSuccess: Color(0xFF0F172A),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF0F172A),
    muted: Color(0xFF1E293B),
    inputBorder: Color(0xFF334155),
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? muted,
    Color? inputBorder,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      muted: muted ?? this.muted,
      inputBorder: inputBorder ?? this.inputBorder,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
