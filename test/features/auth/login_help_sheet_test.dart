import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/platform/phone_dialer.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

void main() {
  String? copied;

  setUp(() => copied = null);

  void mockClipboard(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  testWidgets('hides the call button when no support phone is set', (
    tester,
  ) async {
    await pumpApp(tester, const LoginHelpSheet(phone: '   '));

    expect(find.text(_l10n.authHelpBody), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets(
    'shows the call button and opens the dialer when a phone is set',
    (tester) async {
      mockClipboard(tester);
      String? dialed;
      const phone = '+992900112233';

      await pumpApp(
        tester,
        const LoginHelpSheet(phone: ' $phone '),
        overrides: [
          phoneDialerProvider.overrideWithValue((number) async {
            dialed = number;
            return true;
          }),
        ],
      );

      final buttonLabel = '${_l10n.phoneCallTooltip} · ${formatPhone(phone)}';
      expect(find.text(buttonLabel), findsOneWidget);

      await tester.tap(find.text(buttonLabel));
      await tester.pumpAndSettle();

      expect(dialed, phone);
      expect(copied, isNull);
    },
  );

  testWidgets('copies the number and shows a toast when dialing fails', (
    tester,
  ) async {
    mockClipboard(tester);
    const phone = '+992900112233';

    await pumpApp(
      tester,
      const LoginHelpSheet(phone: phone),
      overrides: [phoneDialerProvider.overrideWithValue((_) async => false)],
    );

    final buttonLabel = '${_l10n.phoneCallTooltip} · ${formatPhone(phone)}';
    await tester.tap(find.text(buttonLabel));
    await tester.pumpAndSettle();

    expect(copied, phone);
    expect(
      find.text(_l10n.phoneCallFailedCopied(formatPhone(phone))),
      findsOneWidget,
    );
  });
}
