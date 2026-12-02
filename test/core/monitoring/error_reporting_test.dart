import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/monitoring/error_reporting.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  test('without a key the app just runs, nothing is set up', () async {
    var ran = false;
    // Tests are built without SENTRY_DSN.
    await runWithErrorReporting(() async => ran = true);
    expect(ran, isTrue);
    expect(Sentry.isEnabled, isFalse);
  });

  test('an event loses the user, the request and the device name', () {
    final event = SentryEvent(
      user: SentryUser(id: '7', username: 'mentor1', email: 'a@b.tj'),
      request: SentryRequest(
        url: 'https://example.test/api/Student?name=Ali',
        headers: {'Authorization': 'Bearer token'},
      ),
      serverName: 'Phone of Ali',
    );

    final scrubbed = scrubEvent(event);

    expect(scrubbed.user, isNull);
    expect(scrubbed.request, isNull);
    expect(scrubbed.serverName, isNull);
  });

  test('an HTTP breadcrumb keeps the path and the status, not the query', () {
    final crumb = Breadcrumb.http(
      url: Uri.parse('https://example.test/api/Group?name=Ali&pageNumber=1'),
      method: 'GET',
      statusCode: 500,
    );

    final scrubbed = scrubBreadcrumb(crumb)!;

    expect(scrubbed.data?['url'], 'https://example.test/api/Group');
    expect(scrubbed.data?['status_code'], 500);
    expect(scrubbed.data, isNot(contains('http.query')));
    expect(scrubbed.message, isNull);
  });

  test('a navigation breadcrumb passes as it is', () {
    final crumb = Breadcrumb(
      type: 'navigation',
      category: 'navigation',
      data: {'from': '/today', 'to': '/groups/12'},
    );

    expect(scrubBreadcrumb(crumb), same(crumb));
    expect(crumb.data?['to'], '/groups/12');
  });
}
