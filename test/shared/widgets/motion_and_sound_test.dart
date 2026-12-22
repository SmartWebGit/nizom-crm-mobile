import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_rolling_text.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_shake.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

/// Pull to refresh, the switch, rolling figures, the form check and the search clear button.
void main() {
  late List<AppSound> played;
  late List<String> vibrations;

  setUp(() {
    played = recordSounds();
    vibrations = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            vibrations.add(call.arguments as String);
          }
          return null;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  testWidgets('pulling the list down refreshes it with a tick', (tester) async {
    var refreshed = 0;
    await pumpApp(
      tester,
      AppRefresh(
        onRefresh: () async => refreshed++,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [SizedBox(height: 100, child: Text('row'))],
        ),
      ),
    );

    await tester.fling(find.text('row'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(refreshed, 1);
    expect(vibrations, contains('HapticFeedbackType.selectionClick'));
    expect(played, isEmpty);
  });

  testWidgets(
    'the switch ticks and plays its new state; a disabled one does not',
    (tester) async {
      var value = false;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              AppSwitch(
                key: const Key('on'),
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
              const AppSwitch(key: Key('off'), value: false, onChanged: null),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('on')));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      expect(played, [AppSound.on]);
      expect(vibrations, ['HapticFeedbackType.selectionClick']);

      await tester.tap(find.byKey(const Key('on')));
      await tester.pumpAndSettle();
      expect(value, isFalse);
      expect(played, [AppSound.on, AppSound.off]);

      await tester.tap(find.byKey(const Key('off')));
      await tester.pumpAndSettle();
      expect(played, [AppSound.on, AppSound.off]);
    },
  );

  group('AppRollingText', () {
    test('orders the figures by the number written in them', () {
      expect(
        RollingFigure('1 500 TJS').compareTo(RollingFigure('900 TJS')),
        greaterThan(0),
      );
      expect(
        RollingFigure('−300 TJS').compareTo(RollingFigure('0 TJS')),
        lessThan(0),
      );
      expect(RollingFigure('12,5').number, 12.5);
      expect(RollingFigure('Не указано').number, 0);
      expect(RollingFigure('2026-12').number, 2026);
      expect(RollingFigure('5 TJS'), RollingFigure('5 TJS'));
    });

    testWidgets('a new figure rolls in and the old one leaves', (tester) async {
      Widget figure(String text) => Center(child: AppRollingText(text));
      await pumpApp(tester, figure('100 TJS'));
      expect(find.text('100 TJS'), findsOneWidget);

      await tester.pumpWidget(testApp(figure('250 TJS')));
      await tester.pump(const Duration(milliseconds: 50));
      // Both are on screen while the counter rolls.
      expect(find.text('100 TJS'), findsOneWidget);
      expect(find.text('250 TJS'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('100 TJS'), findsNothing);
      expect(find.text('250 TJS'), findsOneWidget);
    });
  });

  group('validateForm', () {
    final pickerFormKey = GlobalKey<FormState>();
    Future<GlobalKey<FormState>> pumpForm(WidgetTester tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        Form(
          key: formKey,
          child: ListView(
            children: [
              AppTextField(
                controller: controller,
                label: 'Имя',
                validator: (v) => (v ?? '').isEmpty ? 'Введите имя' : null,
              ),
            ],
          ),
        ),
      );
      return formKey;
    }

    testWidgets('a wrong field shakes with the error buzz and a warning', (
      tester,
    ) async {
      final formKey = await pumpForm(tester);
      await letTheLastAlarmPass(tester);

      expect(validateForm(formKey), isFalse);
      // A double tap on "Save": still one alarm.
      expect(validateForm(formKey), isFalse);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final shake = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(AppShake),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(shake.transform.getTranslation().x, isNot(0));
      expect(played, [AppSound.warning]);
      expect(vibrations, contains('HapticFeedbackType.heavyImpact'));
      await tester.pumpAndSettle();
      // The shake keeps the field: its error text stays under it.
      expect(find.text('Введите имя'), findsOneWidget);
    });

    /// How far the shake has moved the picker right now.
    double shiftOfPicker(WidgetTester tester) => tester
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(AppShake),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform
        .getTranslation()
        .x;

    Widget select({String? error}) => Form(
      key: pickerFormKey,
      child: AppSelect<int>(
        label: 'Статус',
        options: const [AppSelectOption(value: 1, label: 'Активен')],
        value: null,
        errorText: error,
        onChanged: (_) {},
      ),
    );

    testWidgets('a picker shakes and warns when its error appears', (
      tester,
    ) async {
      await pumpApp(tester, select());
      await tester.pump(const Duration(milliseconds: 400));
      expect(shiftOfPicker(tester), 0);
      await letTheLastAlarmPass(tester);

      await tester.pumpWidget(testApp(select(error: 'Выберите статус')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(shiftOfPicker(tester), isNot(0));
      expect(played, [AppSound.warning]);
      expect(vibrations, contains('HapticFeedbackType.heavyImpact'));
      await tester.pumpAndSettle();
      expect(find.text('Выберите статус'), findsOneWidget);
    });

    testWidgets('"Save" shakes and buzzes a picker whose error stays', (
      tester,
    ) async {
      await pumpApp(tester, select(error: 'Выберите статус'));
      await tester.pumpAndSettle();
      expect(shiftOfPicker(tester), 0);
      expect(vibrations, isEmpty);
      await letTheLastAlarmPass(tester);

      // The form's own fields are fine: the caller still checks the picker.
      expect(validateForm(pickerFormKey), isTrue);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(shiftOfPicker(tester), isNot(0));
      expect(played, [AppSound.warning]);
      expect(vibrations, contains('HapticFeedbackType.heavyImpact'));
      await tester.pumpAndSettle();
    });

    testWidgets('a valid form passes quietly', (tester) async {
      final formKey = await pumpForm(tester);
      await tester.enterText(find.byType(TextFormField), 'Али');

      expect(validateForm(formKey), isTrue);
      await tester.pumpAndSettle();
      expect(played, isEmpty);
      expect(vibrations, isEmpty);
    });
  });

  testWidgets('the search clear button appears with the text and clears it', (
    tester,
  ) async {
    final queries = <String>[];
    await pumpApp(tester, SearchField(hint: 'Поиск', onChanged: queries.add));
    expect(find.byIcon(LucideIcons.x), findsNothing);

    await tester.enterText(find.byType(TextField), 'Али');
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.x), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.x), findsNothing);
    expect(queries.last, '');
    expect(vibrations, ['HapticFeedbackType.selectionClick']);
  });
}
