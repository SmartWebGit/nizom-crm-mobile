import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';

import '../../support/fake_http_adapter.dart';

FakeHttpAdapter _adapter() => FakeHttpAdapter.json({
  'statusCode': 200,
  'pageNumber': 1,
  'pageSize': 1,
  'totalPages': 7,
  'totalRecords': 7,
  'data': <Object?>[],
});

Future<int> _count(FakeHttpAdapter adapter, Role role) {
  final container = ProviderContainer(
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      currentUserProvider.overrideWithValue(
        AuthUser(id: '1', fullName: 'A', role: role),
      ),
      centerIdFilterProvider.overrideWithValue(null),
      unmarkedNeedsBranchProvider.overrideWithValue(role == Role.superAdmin),
    ],
  );
  addTearDown(container.dispose);
  container.listen(unmarkedCountProvider, (_, _) {});
  return container.read(unmarkedCountProvider.future);
}

void main() {
  test('the staff get the total of the server', () async {
    final adapter = _adapter();
    expect(await _count(adapter, Role.admin), 7);
    expect(adapter.requests.single.queryParameters['pageSize'], 1);
  });

  test('a role without the screen never asks', () async {
    final adapter = _adapter();
    expect(await _count(adapter, Role.mentor), 0);
    expect(adapter.requests, isEmpty);
  });

  test('a SuperAdmin without a branch never asks', () async {
    final adapter = _adapter();
    expect(await _count(adapter, Role.superAdmin), 0);
    expect(adapter.requests, isEmpty);
  });
}
