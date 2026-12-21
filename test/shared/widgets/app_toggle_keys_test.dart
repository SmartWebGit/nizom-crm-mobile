import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toggle_keys.dart';

import '../../support/test_app.dart';

const _days = [
  AppSelectOption(value: 1, label: 'Пн'),
  AppSelectOption(value: 2, label: 'Вт'),
  AppSelectOption(value: 3, label: 'Ср'),
  AppSelectOption(value: 4, label: 'Чт'),
  AppSelectOption(value: 5, label: 'Пт'),
  AppSelectOption(value: 6, label: 'Сб'),
  AppSelectOption(value: 7, label: 'Вс'),
];

void main() {
  testWidgets('a tap turns a key on and off, the row keeps its shape', (
    tester,
  ) async {
    var value = <int>{2};
    await tester.binding.setSurfaceSize(const Size(360, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      testApp(
        StatefulBuilder(
          builder: (context, setState) => AppToggleKeys<int>(
            options: _days,
            value: value,
            onChanged: (next) => setState(() => value = next),
          ),
        ),
      ),
    );

    final before = tester.getSize(find.text('Вт'));
    // All seven keys stand in one row on a narrow phone.
    expect(
      tester.getTopLeft(find.text('Вс')).dy,
      tester.getTopLeft(find.text('Пн')).dy,
    );

    await tester.tap(find.text('Пт'));
    await tester.pumpAndSettle();
    expect(value, {2, 5});

    await tester.tap(find.text('Вт'));
    await tester.pumpAndSettle();
    expect(value, {5});
    expect(tester.getSize(find.text('Вт')), before);
  });

  testWidgets('a key turned on selects, turned off deselects', (tester) async {
    final played = AppSounds.debugPlayed = [];
    AppSounds.level = SoundLevel.all;
    addTearDown(() {
      AppSounds.debugPlayed = null;
      AppSounds.level = SoundLevel.off;
    });
    var value = <int>{2};
    await tester.pumpWidget(
      testApp(
        StatefulBuilder(
          builder: (context, setState) => AppToggleKeys<int>(
            options: _days,
            value: value,
            onChanged: (next) => setState(() => value = next),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Пт'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вт'));
    await tester.pumpAndSettle();
    expect(value, {5});
    expect(played, ['select', 'deselect']);
  });

  testWidgets('switched off, the keys do not change', (tester) async {
    final calls = <Set<int>>[];
    await tester.pumpWidget(
      testApp(
        AppToggleKeys<int>(
          options: _days,
          value: const {1},
          enabled: false,
          onChanged: calls.add,
        ),
      ),
    );

    await tester.tap(find.text('Ср'));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
  });
}
