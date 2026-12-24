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

  /// Turns a server file path (`/uploads/a.png`) into a full URL. Already absolute URLs pass through.
  static String? fileUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$apiUrl$path';
  }
}
