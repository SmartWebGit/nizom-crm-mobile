import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Runs the app with crash reporting to Sentry when a key is given (`SENTRY_DSN`), else just runs
/// it. Only what breaks is sent: no screenshots, no view tree, no taps, no performance traces,
/// and nothing that tells who the person is (see [scrubEvent], [scrubBreadcrumb]).
Future<void> runWithErrorReporting(
  Future<void> Function() runApp, {
  String dsn = Env.sentryDsn,
}) async {
  if (dsn.isEmpty) {
    await runApp();
    return;
  }
  await SentryFlutter.init((options) {
    options
      ..dsn = dsn
      ..environment = Env.sentryEnvironment
      ..sendDefaultPii = false
      ..attachScreenshot = false
      ..attachViewHierarchy = false
      ..enableUserInteractionBreadcrumbs = false
      ..enableUserInteractionTracing = false
      ..enableAutoPerformanceTracing = false
      ..tracesSampleRate = 0;
    options.beforeSend = (event, _) => scrubEvent(event);
    options.beforeBreadcrumb = (breadcrumb, _) => scrubBreadcrumb(breadcrumb);
  }, appRunner: runApp);
}

/// Drops from an event what could point at a person: the user, the request (headers carry the
/// token, the body names and phones) and the device name.
SentryEvent scrubEvent(SentryEvent event) {
  event
    ..user = null
    ..request = null
    ..serverName = null;
  return event;
}

/// Keeps a breadcrumb's path and status but not its query (`?name=…` is a search) or message, which
/// for HTTP repeats the full URL.
Breadcrumb? scrubBreadcrumb(Breadcrumb? breadcrumb) {
  if (breadcrumb == null) return null;
  final data = breadcrumb.data;
  final url = data?['url'];
  if (data != null && url is String) {
    data['url'] = url.split('?').first;
    data.remove('http.query');
  }
  if (breadcrumb.type == 'http') breadcrumb.message = null;
  return breadcrumb;
}
