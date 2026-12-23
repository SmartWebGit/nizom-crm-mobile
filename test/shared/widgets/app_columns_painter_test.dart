import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_painter.dart';

void main() {
  test(
    'the top of the scale is round, above the figures, with a whole half',
    () {
      expect(AppColumnsPainter.scaleTop(0), 2);
      expect(AppColumnsPainter.scaleTop(1), 2);
      expect(AppColumnsPainter.scaleTop(7), 8);
      expect(AppColumnsPainter.scaleTop(10), 10);
      expect(AppColumnsPainter.scaleTop(11), 12);
      expect(AppColumnsPainter.scaleTop(95), 100);
      expect(AppColumnsPainter.scaleTop(1230), 1600);
      for (final max in [1, 3, 9, 14, 27, 88, 101, 999, 4321]) {
        final top = AppColumnsPainter.scaleTop(max);
        expect(top, greaterThanOrEqualTo(max));
        expect(top / 2 % 1, 0, reason: '$max');
      }
    },
  );
}
