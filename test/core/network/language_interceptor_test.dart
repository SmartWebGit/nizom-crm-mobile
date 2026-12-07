import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/language_interceptor.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  test('every request says the current app language', () async {
    var language = 'ru';
    final adapter = FakeHttpAdapter.json({'data': null});
    final dio = fakeDio(adapter)
      ..interceptors.add(LanguageInterceptor(() => language));

    await dio.get<Object?>('/notifications');
    language = 'tg';
    await dio.get<Object?>('/notifications');

    expect(adapter.requests.map((r) => r.headers['Accept-Language']), [
      'ru',
      'tg',
    ]);
  });
}
