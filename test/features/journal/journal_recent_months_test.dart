import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';

void main() {
  const current = JournalMonth(2026, 12);

  test('the last four past months, oldest first, coming ones left out', () {
    final months = recentPastMonths(const [
      JournalMonth(2027, 1),
      JournalMonth(2026, 12),
      JournalMonth(2026, 7),
      JournalMonth(2026, 9),
      JournalMonth(2026, 10),
      JournalMonth(2026, 11),
    ], current);

    expect(months, const [
      JournalMonth(2026, 9),
      JournalMonth(2026, 10),
      JournalMonth(2026, 11),
      JournalMonth(2026, 12),
    ]);
  });

  test('fewer months are kept as they are; none gives none', () {
    expect(recentPastMonths(const [JournalMonth(2026, 11)], current), const [
      JournalMonth(2026, 11),
    ]);
    expect(recentPastMonths(const [], current), isEmpty);
  });
}
