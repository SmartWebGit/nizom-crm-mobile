import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_scale.dart';

void main() {
  test(
    'the top of the scale is round, above the figures, with a whole half',
    () {
      expect(AppColumnsScale.roundTop(0), 2);
      expect(AppColumnsScale.roundTop(1), 2);
      expect(AppColumnsScale.roundTop(7), 8);
      expect(AppColumnsScale.roundTop(10), 10);
      expect(AppColumnsScale.roundTop(11), 12);
      expect(AppColumnsScale.roundTop(95), 100);
      expect(AppColumnsScale.roundTop(1230), 1600);
      for (final max in [1, 3, 9, 14, 27, 88, 101, 999, 4321]) {
        final top = AppColumnsScale.roundTop(max);
        expect(top, greaterThanOrEqualTo(max));
        expect(top / 2 % 1, 0, reason: '$max');
      }
    },
  );

  test('stacked columns: the scale holds their sum', () {
    final scale = AppColumnsScale.fit([
      [30, 10],
      [5, 0],
    ]);
    expect(scale, const AppColumnsScale(top: 40));
    expect(scale.mirrored, isFalse);
    expect(scale.zero, 1);
    expect(scale.marks, [
      (at: 0.0, value: 40),
      (at: 0.5, value: 20),
      (at: 1.0, value: 0),
    ]);
  });

  group('mirrored columns', () {
    test('both sides go by one scale from the line of zero', () {
      final scale = AppColumnsScale.fit([
        [3000, 0],
        [0, 1000],
      ], mirrored: true);
      expect(scale, const AppColumnsScale(top: 3000, bottom: 1000));
      expect(scale.zero, 0.75);
      expect(scale.marks.map((mark) => mark.value), [3000, 0, 1000]);
    });

    test('a small or an empty side still has room for its figure', () {
      final scale = AppColumnsScale.fit([
        [8000, 0],
      ], mirrored: true);
      expect(scale, const AppColumnsScale(top: 8000, bottom: 2000));
      final empty = AppColumnsScale.fit([
        [0, 0],
      ], mirrored: true);
      expect(empty.top, greaterThan(0));
      expect(empty.bottom, greaterThan(0));
    });

    test('a day with more taken back than got does not break the scale', () {
      final scale = AppColumnsScale.fit([
        [-500, 100],
      ], mirrored: true);
      expect(scale.top, greaterThan(0));
      // What was taken back goes down beside what was spent.
      expect(scale.bottom, 600);
    });
  });
}
