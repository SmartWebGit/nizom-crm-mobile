import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  test(
    'the warnings are of the branch a SuperAdmin picked, as the screens they '
    'open',
    () async {
      final adapter = FakeHttpAdapter(
        (options) async => switch (options.path) {
          '/CashControl/summary' => jsonBody({'data': <String, Object?>{}}),
          _ => jsonBody({
            'pageNumber': 1,
            'pageSize': 50,
            'totalPages': 0,
            'totalRecords': 0,
            'data': <Object?>[],
          }),
        },
      );
      final container = ProviderContainer(
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          centerIdFilterProvider.overrideWithValue(3),
        ],
      );
      addTearDown(container.dispose);

      container
        ..listen(deskCashAlertsProvider, (_, _) {})
        ..listen(deskExpiringSubgroupsProvider, (_, _) {});
      await container.read(deskCashAlertsProvider.future);
      await container.read(deskExpiringSubgroupsProvider.future);

      expect(
        {
          for (final request in adapter.requests)
            request.path: request.queryParameters['centerId'],
        },
        {'/CashControl/summary': 3, '/ClusterGroup/expiring-subgroups': 3},
      );
    },
  );
}
