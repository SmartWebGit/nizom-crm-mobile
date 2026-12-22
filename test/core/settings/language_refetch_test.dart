import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/settings/language_refetch.dart';

void main() {
  test('asks again for loaded data, also after an earlier reload', () async {
    final refetch = LanguageRefetch();
    var loads = 0;
    var plain = 0;
    final data = FutureProvider<int>((ref) async => ++loads);
    final flag = Provider<int>((ref) => ++plain);
    final container = ProviderContainer(observers: [refetch]);
    addTearDown(container.dispose);
    container
      ..listen(data, (_, _) {})
      ..listen(flag, (_, _) {});
    await container.read(data.future);

    refetch.refetch(container);
    await container.pump();
    await container.read(data.future);
    expect(loads, 2);

    refetch.refetch(container);
    await container.pump();
    await container.read(data.future);
    expect(loads, 3);
    // Only loaded data is asked for again.
    expect(plain, 1);
  });
}
