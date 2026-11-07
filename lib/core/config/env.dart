/// Build-time configuration. Values come from `--dart-define`, never from source code.
///
///     flutter run --dart-define=API_URL=https://example.com
///
/// `API_URL` is the server root without `/api` (same meaning as `VITE_API_URL` on the web).
abstract final class Env {
  static const String apiUrl = String.fromEnvironment('API_URL');

  static bool get isConfigured => apiUrl.isNotEmpty;

  /// Base URL of every API request.
  static String get apiBaseUrl => '$apiUrl/api';

  /// Turns a server file path (`/uploads/a.png`) into a full URL. Already absolute URLs pass through.
  static String? fileUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$apiUrl$path';
  }
}
