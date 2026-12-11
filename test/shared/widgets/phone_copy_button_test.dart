import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_copy_button.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('copies the number and says so', (tester) async {
    String? copied;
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

    await pumpApp(tester, const PhoneCopyButton(phone: ' +992900000123 '));
    await tester.tap(find.byIcon(LucideIcons.phone));
    await tester.pumpAndSettle();

    expect(copied, '+992900000123');
    expect(
      find.text('Номер ${formatPhone('+992900000123')} скопирован'),
      findsOneWidget,
    );
  });

  testWidgets('no number: nothing is drawn', (tester) async {
    await pumpApp(tester, const PhoneCopyButton(phone: '  '));
    expect(find.byIcon(LucideIcons.phone), findsNothing);
  });
}
