import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/file_download.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  // The binding answers every real request with an empty 400: nothing leaves the test.
  TestWidgetsFlutterBinding.ensureInitialized();

  FakeHttpAdapter file(List<int> bytes) =>
      FakeHttpAdapter((_) async => ResponseBody.fromBytes(bytes, 200));

  Matcher failsWith(ApiErrorKind kind) =>
      throwsA(isA<ApiException>().having((error) => error.kind, 'kind', kind));

  test('a route of the API gives the bytes of the file', () async {
    final adapter = file([1, 2, 3]);
    final bytes = await downloadBytes(fakeDio(adapter), '/Mentor/document/7');
    expect(bytes, [1, 2, 3]);
    expect(adapter.requests.single.path, '/Mentor/document/7');
    expect(adapter.requests.single.responseType, ResponseType.bytes);
  });

  test(
    'a full address on our own server goes through the same client',
    () async {
      final adapter = file([7]);
      await downloadBytes(fakeDio(adapter), 'https://test.local/uploads/a.pdf');
      expect(adapter.requests.single.uri.path, '/uploads/a.pdf');
    },
  );

  test('another host is asked without our client and its token', () async {
    final adapter = file([7]);
    await expectLater(
      downloadBytes(fakeDio(adapter), 'https://files.example.com/a.pdf'),
      throwsA(isA<ApiException>()),
    );
    expect(adapter.requests, isEmpty);
  });

  test('an empty file is an error: there is nothing to open', () async {
    await expectLater(
      downloadBytes(fakeDio(file(const [])), '/Student/document/52'),
      failsWith(ApiErrorKind.unknown),
    );
  });

  test('a missing file says so by its status', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 404}, statusCode: 404);
    await expectLater(
      downloadBytes(fakeDio(adapter), '/Student/document/52'),
      failsWith(ApiErrorKind.notFound),
    );
  });
}
