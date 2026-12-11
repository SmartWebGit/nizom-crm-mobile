import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nizom_crm_mobile/core/platform/phone_dialer.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';

import '../../support/test_app.dart';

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

  testWidgets('opens the dialer with the number', (tester) async {
    mockClipboard(tester);
    String? dialed;
    await pumpApp(
      tester,
      const PhoneCallButton(phone: ' +992900000123 '),
      overrides: [
        phoneDialerProvider.overrideWithValue((number) async {
          dialed = number;
          return true;
        }),
      ],
    );
    await tester.tap(find.byIcon(LucideIcons.phone));
    await tester.pumpAndSettle();

    expect(dialed, '+992900000123');
    expect(copied, isNull);
  });

  testWidgets('a phone that cannot call copies the number and says so', (
    tester,
  ) async {
    mockClipboard(tester);
    await pumpApp(
      tester,
      const PhoneCallButton(phone: '+992900000123'),
      overrides: [phoneDialerProvider.overrideWithValue((_) async => false)],
    );
    await tester.tap(find.byIcon(LucideIcons.phone));
    await tester.pumpAndSettle();

    expect(copied, '+992900000123');
    expect(
      find.text(
        'Позвонить не получилось. Номер ${formatPhone('+992900000123')} '
        'скопирован',
      ),
      findsOneWidget,
    );
  });

  testWidgets('no number: nothing is drawn', (tester) async {
    await pumpApp(tester, const PhoneCallButton(phone: '  '));
    expect(find.byIcon(LucideIcons.phone), findsNothing);
  });
}
