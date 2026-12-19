import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/tasks/data/tasks_repository.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_attachment.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_attachment_row.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_attachments_block.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_file_picker.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

const _file = {
  'id': 88,
  'taskId': 57,
  'fileName': '3f1c.pdf',
  'originalFileName': 'akt-oktyabr.pdf',
  'filePath': '/uploads/tasks/3f1c.pdf',
  'sizeBytes': 182344,
  'uploadedByUserId': 21,
  'uploadedByFullName': 'Мадина Юсупова',
  'createdAt': '2026-11-07T09:32:00+00:00',
};

Future<FakeHttpAdapter> _open(
  WidgetTester tester, {
  required Role role,
  String userId = '21',
  bool canWrite = true,
  bool readOnly = false,
  FakeFilePicker? picker,
}) async {
  final adapter = FakeHttpAdapter((request) async {
    if (request.method == 'GET' && request.path == '/tasks/57/attachments') {
      return jsonBody({
        'statusCode': 200,
        'data': [_file],
      });
    }
    return jsonBody({'statusCode': 200});
  });
  await tester.binding.setSurfaceSize(const Size(400, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final List<Override> overrides = [
    dioProvider.overrideWithValue(fakeDio(adapter)),
    isReadOnlyProvider.overrideWithValue(readOnly),
    currentRoleProvider.overrideWithValue(role),
    currentUserProvider.overrideWithValue(
      AuthUser(id: userId, fullName: 'Тест', role: role),
    ),
    if (picker != null) appFilePickerProvider.overrideWithValue(picker),
  ];
  await pumpApp(
    tester,
    SingleChildScrollView(
      child: TaskAttachmentsBlock(taskId: 57, canWrite: canWrite),
    ),
    overrides: overrides,
  );
  return adapter;
}

Finder get _trash => find.byTooltip(_l10n.tasksAttachmentDelete);

void main() {
  testWidgets('a file shows its name, size and who uploaded it', (
    tester,
  ) async {
    await _open(tester, role: Role.mentor);

    expect(find.text('akt-oktyabr.pdf'), findsOneWidget);
    expect(find.textContaining('179 КБ'), findsOneWidget);
    expect(find.textContaining('Мадина Юсупова'), findsOneWidget);
    expect(find.byType(TaskAttachmentRow), findsOneWidget);
  });

  testWidgets('the one who uploaded a file may delete it', (tester) async {
    final adapter = await _open(tester, role: Role.mentor);

    expect(_trash, findsOneWidget);
    await tester.tap(_trash);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(AppButton, _l10n.tasksAttachmentDelete),
    );
    await tester.pumpAndSettle();

    final delete = adapter.requests.firstWhere((r) => r.method == 'DELETE');
    expect(delete.path, '/tasks/57/attachments/88');
  });

  testWidgets('another mentor cannot delete it', (tester) async {
    await _open(tester, role: Role.mentor, userId: '99');
    expect(_trash, findsNothing);
  });

  testWidgets('a reviewer who did not upload it still may delete it', (
    tester,
  ) async {
    await _open(tester, role: Role.manager, userId: '99');
    expect(_trash, findsOneWidget);
  });

  testWidgets('"Add a file" sends the chosen file as a form field "file"', (
    tester,
  ) async {
    final picker = FakeFilePicker(file: FakeFilePicker.pdf('akt.pdf'));
    final adapter = await _open(tester, role: Role.mentor, picker: picker);

    await tester.tap(find.text(_l10n.tasksAttachmentAdd));
    await tester.pumpAndSettle();

    expect(picker.asked.single, AppFilePicker.documentExtensions);
    final post = adapter.requests.firstWhere((r) => r.method == 'POST');
    expect(post.path, '/tasks/57/attachments');
    final data = post.data as FormData;
    expect(data.files.single.key, 'file');
    expect(data.files.single.value.filename, 'akt.pdf');
  });

  testWidgets('closing the chooser sends nothing', (tester) async {
    final adapter = await _open(
      tester,
      role: Role.mentor,
      picker: FakeFilePicker(),
    );

    await tester.tap(find.text(_l10n.tasksAttachmentAdd));
    await tester.pumpAndSettle();

    expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
  });

  testWidgets('with no right to write there is no "Add a file"', (
    tester,
  ) async {
    await _open(tester, role: Role.mentor, canWrite: false);
    expect(find.text(_l10n.tasksAttachmentAdd), findsNothing);
  });

  testWidgets('with the subscription paused no file is sent', (tester) async {
    final picker = FakeFilePicker(file: FakeFilePicker.pdf());
    final adapter = await _open(
      tester,
      role: Role.mentor,
      readOnly: true,
      picker: picker,
    );

    await tester.tap(find.text(_l10n.tasksAttachmentAdd));
    await tester.pumpAndSettle();

    expect(picker.asked, isEmpty);
    expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
  });

  test(
    'the share sheet gets the server\'s type, a spreadsheet is not Word',
    () {
      final xlsx = TaskAttachment.fromJson({
        'id': 1,
        'originalFileName': 'sheet.xlsx',
        'contentType':
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      });
      final zip = Uint8List.fromList([0x50, 0x4B, 0x03, 0x04]);
      expect(TaskAttachmentRow.shareMime(xlsx, zip), contains('spreadsheetml'));
      final old = TaskAttachment.fromJson({'id': 2, 'fileName': 'a.pdf'});
      expect(
        TaskAttachmentRow.shareMime(
          old,
          Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
        ),
        'application/pdf',
      );
    },
  );

  test(
    'the download asks the address it was given and refuses an empty file',
    () async {
      final adapter = FakeHttpAdapter(
        (request) async => ResponseBody.fromBytes([1, 2, 3], 200),
      );
      final repository = TasksRepository(fakeDio(adapter));
      final bytes = await repository.download(
        'https://test.local/uploads/tasks/a.pdf',
      );
      expect(bytes, [1, 2, 3]);
      expect(adapter.requests.single.uri.path, '/uploads/tasks/a.pdf');

      final empty = TasksRepository(
        fakeDio(FakeHttpAdapter((_) async => ResponseBody.fromBytes([], 200))),
      );
      await expectLater(
        empty.download('https://test.local/uploads/tasks/a.pdf'),
        throwsA(isA<ApiException>()),
      );
    },
  );
}
