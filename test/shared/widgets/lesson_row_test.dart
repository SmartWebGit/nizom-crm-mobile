import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('time, group, line and badge; a tap opens', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      LessonRow(
        time: '14:00',
        title: 'English B1',
        subtitle: 'until 15:30 · Room 204',
        badge: const StatusBadge(label: 'in 1 h', tone: AppTone.neutral),
        onTap: () => taps++,
      ),
    );
    expect(find.text('14:00'), findsOneWidget);
    expect(find.text('English B1'), findsOneWidget);
    expect(find.text('until 15:30 · Room 204'), findsOneWidget);
    expect(find.text('in 1 h'), findsOneWidget);
    expect(
      tester.widget<AppTile>(find.byType(AppTile)).state,
      TileState.normal,
    );

    await tester.tap(find.text('English B1'));
    expect(taps, 1);
  });

  testWidgets('the lesson going on is selected, its time in blue', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const LessonRow(time: '09:00', title: 'Math', live: true),
    );
    expect(
      tester.widget<AppTile>(find.byType(AppTile)).state,
      TileState.selected,
    );
    final time = tester.widget<Text>(find.text('09:00'));
    expect(time.style?.color, AppColors.light.primaryText);
  });

  testWidgets('AppTile keeps the subtitle to subtitleMaxLines', (tester) async {
    await pumpApp(
      tester,
      const AppTile(
        title: 'Group',
        subtitle: 'Mon · Wed, 14:00\nRoom 204\nAziz Saidov',
        subtitleMaxLines: 3,
      ),
    );
    final subtitle = tester.widget<Text>(
      find.text('Mon · Wed, 14:00\nRoom 204\nAziz Saidov'),
    );
    expect(subtitle.maxLines, 3);
  });
}
