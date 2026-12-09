import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/scroll_reveal.dart';

void main() {
  testWidgets('brings the widget of the key to the top of the list', (
    tester,
  ) async {
    final target = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          // A column, not a lazy list: a row far below must be built to be found.
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 2000),
                Text('target', key: target),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('target').hitTestable(), findsNothing);

    // Not awaited: the glide runs on the test clock, which pumpAndSettle moves.
    final done = scrollToWidget(target);
    await tester.pumpAndSettle();
    await done;

    expect(find.text('target').hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(find.text('target')).dy, 0);
  });

  testWidgets('a key that is not built does nothing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await scrollToWidget(GlobalKey());
  });
}
