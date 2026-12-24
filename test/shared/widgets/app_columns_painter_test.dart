import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_painter.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_scale.dart';

const _income = Color(0xFF00AA00);
const _expense = Color(0xFFAA0000);

typedef _Part = ({bool isIncome, double top, double bottom});

/// The parts of the columns as they are drawn on a plot 100 high.
List<_Part> _drawn(List<List<num>> columns, {bool mirrored = true}) {
  final canvas = TestRecordingCanvas();
  AppColumnsPainter(
    columns: columns,
    fills: const [_income, _expense],
    scale: AppColumnsScale.fit(columns, mirrored: mirrored),
    picked: null,
    gridColor: const Color(0xFFCCCCCC),
  ).paint(canvas, const Size(200, 100));
  return [
    for (final call in canvas.invocations)
      if (call.invocation.memberName == #drawRRect)
        (
          isIncome:
              (call.invocation.positionalArguments[1] as Paint).color.g > 0,
          top: (call.invocation.positionalArguments[0] as RRect).top,
          bottom: (call.invocation.positionalArguments[0] as RRect).bottom,
        ),
  ];
}

void main() {
  test('income stands on the line, expense hangs under it', () {
    // The scale is 100 up and 100 down: the line is in the middle.
    final [income, expense] = _drawn([
      [100, 100],
    ]);
    expect(income.isIncome, isTrue);
    expect(income.bottom, lessThan(50));
    expect(income.top, 0);
    expect(expense.isIncome, isFalse);
    expect(expense.top, greaterThan(50));
    expect(expense.bottom, 100);
  });

  test('a day taken back below zero goes to the other side in its colour', () {
    // Yesterday's payment was cancelled today and nothing else came.
    final parts = _drawn([
      [100, 0],
      [-60, 40],
      [0, -100],
    ]);
    expect(parts.map((part) => part.isIncome), [true, false, true, false]);
    final [came, spent, takenBack, refunded] = parts;
    expect(spent.top, greaterThan(50));
    expect(takenBack.top, greaterThan(spent.bottom));
    expect(takenBack.bottom, 100);
    expect(refunded.bottom, lessThan(50));
    expect(refunded.top, came.top);
  });

  test('stacked: parts one over another, an empty one is left out', () {
    final parts = _drawn([
      [50, 50],
      [0, 100],
    ], mirrored: false);
    expect(parts, hasLength(3));
    expect(parts.first.bottom, 100);
    expect(parts[1].bottom, lessThan(parts.first.top));
    expect(parts[1].top, 0);
    expect((parts.last.top, parts.last.bottom), (0, 100));
  });

  test('one among thousands is still seen', () {
    final parts = _drawn([
      [9999, 0],
      [1, 0],
    ]);
    expect(parts.last.bottom - parts.last.top, 2);
  });
}
