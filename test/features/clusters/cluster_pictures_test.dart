import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/data/clusters_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_form.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_form_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_edit_sheet.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

import '../../support/fake_file_picker.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';
import 'support/cluster_samples.dart';

PickedFile _cover() => FakeFilePicker.pdf('cover.png');

Map<String, String> _fields(Object? data) =>
    Map.fromEntries((data! as FormData).fields);

Future<FakeHttpAdapter> _open(
  WidgetTester tester,
  Future<void> Function(BuildContext context) show, {
  FakeFilePicker? picker,
  bool readOnly = false,
}) async {
  final adapter = FakeHttpAdapter(
    (options) async => jsonBody({'statusCode': 200, 'data': <Object>[]}),
  );
  await tester.binding.setSurfaceSize(const Size(400, 2000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => show(context),
          child: const Text('open'),
        ),
      ),
    ),
    scaffold: false,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(readOnly),
      effectiveCenterIdProvider.overrideWithValue(1),
      appFilePickerProvider.overrideWithValue(picker ?? FakeFilePicker()),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return adapter;
}

void main() {
  group('repositories', () {
    test('a cluster picture goes as imageFile, none sends no file', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      final repository = ClustersRepository(fakeDio(adapter));
      const plain = ClusterForm(
        name: 'Медицина',
        durationInMonth: 10,
        price: 1200,
        status: GroupStatus.active,
      );
      await repository.create(plain);
      await repository.update(
        2,
        ClusterForm(
          name: 'Медицина',
          durationInMonth: 10,
          price: 1200,
          status: GroupStatus.active,
          image: _cover(),
        ),
        centerId: 1,
      );

      final [create, update] = adapter.requests;
      expect((create.data as FormData).files, isEmpty);
      final files = (update.data as FormData).files;
      expect(files.single.key, 'imageFile');
      expect(files.single.value.filename, 'cover.png');
    });

    test('a cluster group picture goes as image', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      final repository = CohortsRepository(fakeDio(adapter));
      await repository.update(
        4,
        CohortEdit(name: 'НЦТ', status: GroupStatus.active, image: _cover()),
      );

      final put = adapter.requests.single;
      expect(put.method, 'PUT');
      expect(put.path, '/ClusterGroup');
      expect((put.data as FormData).files.single.key, 'image');
    });

    test('a subgroup picture goes as Image (clusters.md 13.3)', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      await CohortsRepository(fakeDio(adapter)).updateSubgroup(
        4,
        120,
        SubgroupEdit(name: 'Физика', mainMentorId: 7, image: _cover()),
      );

      final put = adapter.requests.single;
      expect(put.path, '/ClusterGroup/4/subgroups/120');
      expect((put.data as FormData).files.single.key, 'Image');
      expect(_fields(put.data)['MentorId'], '7');
    });
  });

  group('forms', () {
    testWidgets('a new cluster: the picked picture is sent with the form', (
      tester,
    ) async {
      final picker = FakeFilePicker(file: _cover());
      final adapter = await _open(
        tester,
        ClusterFormSheet.create,
        picker: picker,
      );

      final fields = find.byType(AppTextField);
      await tester.enterText(fields.at(0), 'Медицина');
      await tester.enterText(fields.at(1), '10');
      await tester.enterText(fields.at(2), '1200');
      await tester.ensureVisible(find.text('Выбрать'));
      await tester.tap(find.text('Выбрать'));
      await tester.pumpAndSettle();
      expect(picker.asked.single, AppFilePicker.imageExtensions);
      expect(find.text('cover.png'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, 'Создать кластер'));
      await tester.pumpAndSettle();
      final post = adapter.requests.singleWhere((r) => r.method == 'POST');
      expect(post.path, '/Cluster');
      expect((post.data as FormData).files.single.key, 'imageFile');
    });

    testWidgets('a cluster group edit: no picture picked sends no file', (
      tester,
    ) async {
      final adapter = await _open(
        tester,
        (context) =>
            CohortEditSheet.show(context, ClusterGroup.fromJson(clusterJson())),
      );

      expect(find.text('Не выбрана, останется прежняя'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
      await tester.pumpAndSettle();
      final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.path, '/ClusterGroup');
      expect((put.data as FormData).files, isEmpty);
    });

    testWidgets('a subscription on pause locks the cluster form', (
      tester,
    ) async {
      final adapter = await _open(
        tester,
        ClusterFormSheet.create,
        readOnly: true,
      );
      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Создать кластер'),
      );
      expect(button.locked, isTrue);
      expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
    });
  });
}
