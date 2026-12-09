import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_counters.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

void main() {
  Future<List<String>> tapAll(
    WidgetTester tester, {
    required int unmarked,
    bool listed = true,
  }) {
    final taps = <String>[];
    return pumpApp(
      tester,
      TodayCounters(
        today: MentorToday(
          lessons: const [],
          attention: [
            if (listed && unmarked > 0)
              AttentionLesson(
                groupId: 1,
                groupName: 'A',
                date: DateTime.utc(2026, 12, 8),
                adminOnly: false,
              ),
          ],
          attentionTotal: unmarked,
          activeGroups: 3,
        ),
        onLessonsTap: () => taps.add('lessons'),
        onUnmarkedTap: () => taps.add('unmarked'),
        onGroupsTap: () => taps.add('groups'),
      ),
    ).then((_) async {
      for (final label in [
        _l10n.todayLessonsCount(0),
        _l10n.todayUnmarkedCount(unmarked),
        _l10n.todayGroupsCount(3),
      ]) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      return taps;
    });
  }

  testWidgets('every plate leads on', (tester) async {
    expect(await tapAll(tester, unmarked: 4), [
      'lessons',
      'unmarked',
      'groups',
    ]);
  });

  testWidgets('nothing unmarked: that plate is only read', (tester) async {
    expect(await tapAll(tester, unmarked: 0), ['lessons', 'groups']);
  });

  testWidgets('a count without rows to scroll to: only read', (tester) async {
    expect(await tapAll(tester, unmarked: 4, listed: false), [
      'lessons',
      'groups',
    ]);
  });
}
