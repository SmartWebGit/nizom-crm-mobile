import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_more_button.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';

import '../../support/fake_file_picker.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

void main() {
  Future<FakeHttpAdapter> open(
    WidgetTester tester,
    FakeFilePicker picker,
  ) async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200, 'data': null});
    await pumpApp(
      tester,
      const MentorMoreButton(mentor: MentorProfile(id: 7, fullName: 'Назаров')),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(Role.manager),
        appFilePickerProvider.overrideWithValue(picker),
      ],
    );
    await tester.tap(find.byTooltip('Действия с ментором'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Загрузить документ'));
    await tester.pumpAndSettle();
    return adapter;
  }

  testWidgets('the chosen file goes to the server as documentFile', (
    tester,
  ) async {
    final picker = FakeFilePicker(file: FakeFilePicker.pdf());
    final adapter = await open(tester, picker);
    expect(picker.asked.single, AppFilePicker.documentExtensions);
    final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, '/Mentor/document');
    expect(put.queryParameters, {'mentorId': 7});
    final files = (put.data as FormData).files;
    expect(files.single.key, 'documentFile');
    expect(files.single.value.filename, 'contract.pdf');
    expect(find.text('Документ сохранён'), findsOneWidget);
  });

  testWidgets('closing the chooser sends nothing', (tester) async {
    final adapter = await open(tester, FakeFilePicker());
    expect(adapter.requests, isEmpty);
  });

  testWidgets('a file over the limit is refused with its size', (tester) async {
    final adapter = await open(
      tester,
      FakeFilePicker(
        error: const FilePickException(maxMegabytes: 50, tooLarge: true),
      ),
    );
    expect(adapter.requests, isEmpty);
    expect(find.text('Файл больше 50 МБ'), findsOneWidget);
  });
}
