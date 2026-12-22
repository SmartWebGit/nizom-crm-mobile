import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/subjects/presentation/widgets/subject_form_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

void main() {
  testWidgets('a typed name is not lost to the close button', (tester) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => SubjectFormSheet.create(context),
          child: const Text('open'),
        ),
      ),
      overrides: [isReadOnlyProvider.overrideWithValue(false)],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Физика');

    await tester.tap(find.byTooltip(_l10n.actionClose));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.formLeaveTitle), findsOneWidget);
    expect(find.byType(SubjectFormSheet), findsOneWidget);
  });
}
