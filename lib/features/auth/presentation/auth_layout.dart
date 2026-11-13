/// Sizes shared by the auth screens (login and "forgot password"), so the two stay the same width.
abstract final class AuthLayout {
  /// The form column never gets wider than this, on a tablet or in landscape.
  static const double formMaxWidth = 420;

  /// Width of the Nizom logo (wordmark) at the top of the login screen.
  static const double logoWidth = 200;
}
