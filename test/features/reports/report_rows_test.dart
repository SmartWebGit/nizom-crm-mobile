import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

import '../../support/fake_http_adapter.dart';
import 'reports_fixtures.dart';

const _link = ReportLink('payments');

/// The rows of a report with two pages. A run with a filter is refused.
({ProviderContainer container, FakeHttpAdapter server}) _open() {
  final server = FakeHttpAdapter((options) async {
    final body = options.data as Map;
    if ((body['filters'] as Map? ?? const {}).isNotEmpty) {
      return jsonBody({'statusCode': 500}, statusCode: 500);
    }
    return jsonBody({
      ...runBody,
      'pageNumber': body['pageNumber'],
      'totalPages': 2,
      'totalRecords': 4,
    });
  });
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(server)),
      centerIdFilterProvider.overrideWithValue(null),
    ],
  );
  addTearDown(container.dispose);
  container.listen(reportRowsProvider(_link), (_, _) {});
  return (container: container, server: server);
}

void main() {
  test('the next page is added under the first one', () async {
    final (:container, :server) = _open();
    await container.read(reportRowsProvider(_link).future);
    await container.read(reportRowsProvider(_link).notifier).loadMore();

    final rows = container.read(reportRowsProvider(_link)).shown;
    expect(rows?.items, hasLength(4));
    expect(rows?.hasNextPage, isFalse);
    expect(server.requests, hasLength(2));
  });

  test('a filter that could not be run: no rows of the run before, and a '
      'scroll does not bring them back', () async {
    final (:container, :server) = _open();
    await container.read(reportRowsProvider(_link).future);

    container
        .read(reportQueryProvider(_link).notifier)
        .set(const ReportQuery().withFilters({'method': 'cash'}));
    await pumpEventQueue();
    expect(container.read(reportRowsProvider(_link)).hasError, isTrue);
    expect(container.read(reportRowsProvider(_link)).shown, isNull);

    final asked = server.requests.length;
    await container.read(reportRowsProvider(_link).notifier).loadMore();
    expect(container.read(reportRowsProvider(_link)).hasError, isTrue);
    expect(container.read(reportRowsProvider(_link)).shown, isNull);
    expect(server.requests, hasLength(asked));
  });
}
