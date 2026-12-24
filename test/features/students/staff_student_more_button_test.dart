import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_more_button.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';

import '../../support/fake_file_picker.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

final _student = StudentProfileDetail.fromJson(const {
  'id': 52,
  'fullName': 'Фаридун Эшонов',
  'gender': 0,
  'activeStatus': 0,
});

Future<FakeHttpAdapter> _pump(
  WidgetTester tester, {
  required Role role,
  bool readOnly = false,
  int? centerId = 3,
  FakeFilePicker? picker,
}) async {
  final adapter = FakeHttpAdapter((_) async => jsonBody({'statusCode': 200}));
  await pumpApp(
    tester,
    StaffStudentMoreButton(student: _student),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(readOnly),
      currentRoleProvider.overrideWithValue(role),
      effectiveCenterIdProvider.overrideWithValue(centerId),
      appFilePickerProvider.overrideWithValue(picker ?? FakeFilePicker()),
    ],
  );
  await tester.tap(find.byTooltip(_l10n.studentMoreActions));
  await tester.pumpAndSettle();
  return adapter;
}

void main() {
  testWidgets('the admin adds to a group, edits and deletes after asking', (
    tester,
  ) async {
    final adapter = await _pump(tester, role: Role.admin);

    expect(find.text(_l10n.studentAddToGroup), findsOneWidget);
    expect(find.text(_l10n.studentEditAction), findsOneWidget);
    await tester.tap(find.text(_l10n.studentDeleteAction));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.studentDeleteConfirm), findsOneWidget);
    await tester.tap(find.text(_l10n.studentDeleteAction).last);
    await tester.pumpAndSettle();

    final delete = adapter.requests.single;
    expect(delete.method, 'DELETE');
    expect(delete.path, '/Student/52');
    expect(find.text(_l10n.studentDeleted), findsOneWidget);
  });

  testWidgets('the document of a student goes to the server', (tester) async {
    final adapter = await _pump(
      tester,
      role: Role.admin,
      picker: FakeFilePicker(file: FakeFilePicker.pdf()),
    );
    await tester.tap(find.text(_l10n.mentorDocumentUpload));
    await tester.pumpAndSettle();

    final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, '/Student/document/52');
    final file = (put.data as FormData).files.single;
    expect(file.key, 'document');
    expect(file.value.filename, 'contract.pdf');
    expect(find.text(_l10n.mentorDocumentSaved), findsOneWidget);
  });

  testWidgets('a paused subscription says why instead of the menu', (
    tester,
  ) async {
    await _pump(tester, role: Role.admin, readOnly: true);

    expect(find.text(_l10n.studentEditAction), findsNothing);
    expect(find.text(_l10n.subscriptionReadOnlyBanner), findsOneWidget);
  });

  testWidgets('a paused subscription leaves the manager only the history', (
    tester,
  ) async {
    await _pump(tester, role: Role.manager, readOnly: true);

    expect(find.text(_l10n.studentEditAction), findsNothing);
    expect(find.text(_l10n.studentDeleteAction), findsNothing);
    expect(find.text(_l10n.auditHistoryAction), findsOneWidget);
  });

  testWidgets('"Write SMS" is there for the branch staff, not while paused', (
    tester,
  ) async {
    await _pump(tester, role: Role.manager);
    expect(find.text(_l10n.studentWriteSms), findsOneWidget);
  });

  testWidgets('no branch picked: no "Write SMS"', (tester) async {
    await _pump(tester, role: Role.superAdmin, centerId: null);
    expect(find.text(_l10n.studentWriteSms), findsNothing);
    expect(find.text(_l10n.studentEditAction), findsOneWidget);
  });

  testWidgets('"Write SMS" opens the campaign form with this student', (
    tester,
  ) async {
    Object? extra;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              Scaffold(body: StaffStudentMoreButton(student: _student)),
        ),
        GoRoute(
          path: AppRoutes.smsNew,
          builder: (_, state) {
            extra = state.extra;
            return const Scaffold();
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(Role.admin),
          effectiveCenterIdProvider.overrideWithValue(3),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: AppLocales.ru,
          supportedLocales: AppLocales.supported,
          localizationsDelegates: AppLocales.delegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.tap(find.byTooltip(_l10n.studentMoreActions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.studentWriteSms));
    await tester.pumpAndSettle();

    final prefill = extra! as SmsCampaignPrefill;
    expect(prefill.draft.type, SmsAudienceType.students);
    expect(prefill.draft.ids, {52});
    expect(prefill.names, {52: 'Фаридун Эшонов'});
  });

  testWidgets('a paused subscription hides "Write SMS"', (tester) async {
    await _pump(tester, role: Role.manager, readOnly: true);
    expect(find.text(_l10n.studentWriteSms), findsNothing);
  });
}
