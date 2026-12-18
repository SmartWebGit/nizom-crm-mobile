import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_pickers_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('the pickers sheet of the UI kit lays out and groups the sum', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SingleChildScrollView(child: KitPickersSection()),
    );

    expect(find.byType(AppPeriodStepper), findsNWidgets(2));
    expect(find.text('1 500 000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
