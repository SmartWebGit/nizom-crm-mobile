import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_slide_switcher.dart';

import '../../support/test_app.dart';

void main() {
  late int value;
  late StateSetter setValue;

  Future<void> pumpSwitcher(WidgetTester tester) => pumpApp(
    tester,
    StatefulBuilder(
      builder: (context, setState) {
        setValue = setState;
        return SizedBox(
          width: 300,
          child: AppSlideSwitcher<num>(value: value, child: Text('v$value')),
        );
      },
    ),
  );

  double x(WidgetTester tester, String text) =>
      tester.getCenter(find.text(text)).dx;

  testWidgets('a bigger value comes from the right, the old one leaves left', (
    tester,
  ) async {
    value = 2;
    await pumpSwitcher(tester);
    final rest = x(tester, 'v2');

    setValue(() => value = 7);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(x(tester, 'v7'), greaterThan(rest));
    expect(x(tester, 'v2'), lessThan(rest));
  });

  testWidgets('a jump back while a step plays keeps the leaving one going on', (
    tester,
  ) async {
    value = 5;
    await pumpSwitcher(tester);
    final rest = x(tester, 'v5');

    // A step forward: v5 leaves to the left.
    setValue(() => value = 6);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    final before = x(tester, 'v5');
    expect(before, lessThan(rest));

    // A jump far back: v5 must not turn around, v6 leaves to the right, v1 comes from the left.
    setValue(() => value = 1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    expect(x(tester, 'v5'), lessThanOrEqualTo(before));
    expect(x(tester, 'v6'), greaterThan(rest));
    expect(x(tester, 'v1'), lessThan(rest));
  });
}
