import 'package:dio/dio.dart';

/// Tells the server the app's language (`Accept-Language`: `tg`, `ru` or `en`), so the texts it
/// writes (notifications, error messages, labels) come in it. Without the header the server
/// answers in Tajik whatever the app shows (`nizom-docs/api/localization.md`).
class LanguageInterceptor extends Interceptor {
  LanguageInterceptor(this._language);

  /// Read on every request: switching the language in the profile applies at once.
  final String Function() _language;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] ??= _language();
    handler.next(options);
  }
}
