import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Sizes shared by the auth screens (login and "forgot password"), so the two stay the same width.
abstract final class AuthLayout {
  /// The form column never gets wider than this, on a tablet or in landscape.
  static const double formMaxWidth = 420;

  /// Width of the Nizom logo (wordmark) at the top of the login screen.
  static const double logoWidth = 220;

  /// Space between the language button and the logo.
  ///
  /// The big vertical gaps of the login screen grow with the screen height: a tall phone is not
  /// left with a cramped top and an empty bottom, and a small one still fits.
  static double logoTopGap(double screenHeight) =>
      _gap(screenHeight, fraction: 0.06, min: AppSpacing.s4, max: 56);

  /// Space between the welcome line and the first field.
  static double formTopGap(double screenHeight) =>
      _gap(screenHeight, fraction: 0.045, min: AppSpacing.s5, max: 44);

  static double _gap(
    double screenHeight, {
    required double fraction,
    required double min,
    required double max,
  }) {
    return (screenHeight * fraction).clamp(min, max).toDouble();
  }
}
