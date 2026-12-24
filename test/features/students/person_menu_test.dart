import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/platform/phone_app.dart';
import 'package:nizom_crm_mobile/core/platform/phone_dialer.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/features/students/presentation/person_menu.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_list_row.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/routed_app.dart';

final _l10n = AppLocalizationsRu();

/// A row that opens the menu of a student; returns the screens opened from it and the chats and
/// calls it started.
Future<({List<OpenedRoute> opened, List<String> started})> _open(
  WidgetTester tester, {
  Role role = Role.admin,
  bool readOnly = false,
  int? centerId = 3,
  String? phone = '+992900101039',
  bool withCall = false,
}) async {
  final started = <String>[];
  final opened = await pumpRoutedApp(
    tester,
    Consumer(
      builder: (context, ref, _) => TextButton(
        onPressed: () => showPersonMenu(
          context,
          ref,
          studentId: 52,
          name: 'Фаридун Эшонов',
          phone: phone,
          withCall: withCall,
        ),
        child: const Text('open'),
      ),
    ),
    overrides: [
      currentRoleProvider.overrideWithValue(role),
      isReadOnlyProvider.overrideWithValue(readOnly),
      effectiveCenterIdProvider.overrideWithValue(centerId),
      phoneDialerProvider.overrideWithValue((number) async {
        started.add('call $number');
        return true;
      }),
      phoneAppOpenerProvider.overrideWithValue((app, number) async {
        started.add('${app.name} $number');
        return app != PhoneApp.telegram;
      }),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return (opened: opened, started: started);
}

void main() {
  testWidgets('the staff take money, write from the branch or from the phone', (
    tester,
  ) async {
    final result = await _open(tester, withCall: true);

    expect(find.text(_l10n.topUpTitle), findsOneWidget);
    expect(find.text(_l10n.studentWriteSms), findsOneWidget);
    expect(find.text(_l10n.phoneCallTooltip), findsOneWidget);
    expect(find.text(_l10n.phoneOwnSms), findsOneWidget);
    expect(find.text(_l10n.phoneCopy), findsOneWidget);
    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();

    expect(result.started, ['whatsApp +992900101039']);
  });

  testWidgets('"Write SMS" opens the campaign form with this student', (
    tester,
  ) async {
    final result = await _open(tester);
    await tester.tap(find.text(_l10n.studentWriteSms));
    await tester.pumpAndSettle();

    final route = result.opened.single;
    expect(route.location, AppRoutes.smsNew);
    final prefill = route.extra! as SmsCampaignPrefill;
    expect(prefill.draft.ids, {52});
    expect(prefill.names, {52: 'Фаридун Эшонов'});
  });

  testWidgets('an app the phone does not have is told about', (tester) async {
    final result = await _open(tester);
    await tester.tap(find.text('Telegram'));
    await tester.pumpAndSettle();

    expect(result.started, ['telegram +992900101039']);
    expect(find.text(_l10n.phoneAppFailed('Telegram')), findsOneWidget);
  });

  testWidgets('a paused subscription leaves only the phone\'s own ways', (
    tester,
  ) async {
    await _open(tester, readOnly: true);

    expect(find.text(_l10n.topUpTitle), findsNothing);
    expect(find.text(_l10n.studentWriteSms), findsNothing);
    expect(find.text(_l10n.phoneOwnSms), findsOneWidget);
    // The row has a phone button of its own.
    expect(find.text(_l10n.phoneCallTooltip), findsNothing);
  });

  testWidgets('without a picked branch there is no campaign to write', (
    tester,
  ) async {
    await _open(tester, role: Role.superAdmin, centerId: null);
    expect(find.text(_l10n.topUpTitle), findsOneWidget);
    expect(find.text(_l10n.studentWriteSms), findsNothing);
  });

  testWidgets('nothing to do and no phone: no empty menu opens', (
    tester,
  ) async {
    await _open(tester, readOnly: true, phone: ' ');
    expect(find.text(_l10n.phoneCopy), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a row of the students list: a tap opens the card, a hold the '
      'menu; the skeleton row does neither', (tester) async {
    const student = StudentListItem(
      id: 52,
      fullName: 'Фаридун Эшонов',
      phone: '+992900101039',
      groups: [],
    );
    final opened = await pumpRoutedApp(
      tester,
      const Column(
        children: [
          StudentListRow(student: student),
          StudentListRow(
            student: StudentListItem(id: 0, fullName: 'Skeleton', groups: []),
            skeleton: true,
          ),
        ],
      ),
      overrides: [
        currentRoleProvider.overrideWithValue(Role.admin),
        isReadOnlyProvider.overrideWithValue(false),
        effectiveCenterIdProvider.overrideWithValue(3),
      ],
    );

    await tester.longPress(find.text('Skeleton'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.phoneCopy), findsNothing);

    await tester.longPress(find.text('Фаридун Эшонов'));
    await tester.pumpAndSettle();
    // The row has no phone button, so the menu calls too.
    expect(find.text(_l10n.phoneCallTooltip), findsOneWidget);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Фаридун Эшонов'));
    await tester.pumpAndSettle();
    expect(opened.single.location, AppRoutes.studentCard(52));
  });
}
