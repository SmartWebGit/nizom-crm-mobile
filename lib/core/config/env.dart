/// Build-time configuration. Values come from `--dart-define`, never from source code.
///
///     flutter run --dart-define=API_URL=https://example.com
///
/// `API_URL` is the server root without `/api` (same meaning as `VITE_API_URL` on the web).
abstract final class Env {
  static const String apiUrl = String.fromEnvironment('API_URL');

  static bool get isConfigured => apiUrl.isNotEmpty;

  /// The web app's address (`--dart-define=WEB_URL=...`), for the links the staff send to people
  /// (the public application form). Empty: such links are not offered.
  static const String webUrl = String.fromEnvironment('WEB_URL');

  /// Optional support phone (`--dart-define=SUPPORT_PHONE=...`) shown as a "Call" button inside
  /// "Need help?" on the login and profile screens. Empty: the button is hidden.
  static const String supportPhone = String.fromEnvironment('SUPPORT_PHONE');

  /// Sentry project key (`--dart-define=SENTRY_DSN=...`). Empty: error reporting is off. The key
  /// only lets the app send events; it still stays out of git, like the server address.
  static const String sentryDsn = String.fromEnvironment('SENTRY_DSN');

  /// `dev` or `prod` in Sentry (`--dart-define=SENTRY_ENV=prod`); `dev` when not given.
  static const String sentryEnvironment = String.fromEnvironment(
    'SENTRY_ENV',
    defaultValue: 'dev',
  );

  /// Base URL of every API request.
  static String get apiBaseUrl => '$apiUrl/api';

  /// Turns a server file path (`/uploads/a.png` or `uploads/a.png`) into a full URL. Already
  /// absolute URLs pass through.
  static String? fileUrl(String? path) => resolveFileUrl(apiUrl, path);

  /// Resolves [path] against [baseUrl], inserting a separating `/` when missing and avoiding
  /// duplicate slashes. Absolute URLs pass through; when [baseUrl] is empty, [path] is returned
  /// unchanged (useful in widget tests with no `API_URL`).
  static String? resolveFileUrl(String baseUrl, String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    if (baseUrl.isEmpty) return path;
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$cleanBase$cleanPath';
  }
}
