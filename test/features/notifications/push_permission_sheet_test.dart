import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/widgets/push_permission_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

final _l10n = AppLocalizationsRu();

Future<void> _pump(WidgetTester tester, Role role) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [currentRoleProvider.overrideWithValue(role)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        home: const Scaffold(body: PushPermissionSheet()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a mentor hears about substitutions and payroll', (tester) async {
    await _pump(tester, Role.mentor);
    expect(find.text(_l10n.pushPermissionText), findsOneWidget);
  });

  testWidgets('a student hears about lessons, grades and payments', (
    tester,
  ) async {
    await _pump(tester, Role.student);
    expect(find.text(_l10n.pushPermissionTextStudent), findsOneWidget);
    expect(find.text(_l10n.pushPermissionText), findsNothing);
  });

  testWidgets('a parent also hears about lessons, grades and payments', (
    tester,
  ) async {
    await _pump(tester, Role.parent);
    expect(find.text(_l10n.pushPermissionTextStudent), findsOneWidget);
    expect(find.text(_l10n.pushPermissionText), findsNothing);
  });
}
