import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';

void main() {
  const formatter = AmountInputFormatter();

  /// Types [text] with the caret at the end, after [before].
  TextEditingValue type(String before, String text, {int? caret}) =>
      formatter.formatEditUpdate(
        TextEditingValue(
          text: before,
          selection: TextSelection.collapsed(offset: before.length),
        ),
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: caret ?? text.length),
        ),
      );

  group('AmountInputFormatter', () {
    test('groups the whole part by thousands while typing', () {
      expect(type('150000', '1500000').text, '1 500 000');
      expect(type('', '999').text, '999');
      expect(type('1 000', '1 0000').text, '10 000');
    });

    test('keeps one separator, as typed, and the fraction ungrouped', () {
      expect(type('2500', '2500,5').text, '2 500,5');
      expect(type('2 500,5', '2 500,5.').text, '2 500,5');
      expect(type('', '1234.5678').text, '1 234.5678');
    });

    test('a pasted sum keeps only its decimal separator', () {
      expect(type('', '1,500.50').text, '1 500.50');
      expect(type('', '1.500.000').text, '1 500 000');
      expect(type('', '1 500,5').text, '1 500,5');
    });

    test('Delete before a group space deletes the digit after it', () {
      // "1| 500": Delete removes the space.
      final value = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '1 500',
          selection: TextSelection.collapsed(offset: 1),
        ),
        const TextEditingValue(
          text: '1500',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      expect(value.text, '100');
      expect(value.selection.extentOffset, 1);
    });

    test('drops letters and other signs', () {
      expect(type('', '12a3-4').text, '1 234');
    });

    test('the caret stays after the same digit', () {
      // "1 234|" -> type 5 in the middle: "12|5 34" before grouping.
      final value = type('1 234', '12534', caret: 3);
      expect(value.text, '12 534');
      expect(value.selection.extentOffset, 4);
    });

    test('backspace after a group space deletes the digit before it', () {
      // "1 |500": the space is removed by backspace.
      final value = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '1 500',
          selection: TextSelection.collapsed(offset: 2),
        ),
        const TextEditingValue(
          text: '1500',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      expect(value.text, '500');
      expect(value.selection.extentOffset, 0);
    });
  });

  test('parseAmountInput reads spaces, a comma or a dot', () {
    expect(parseAmountInput('1 500 000'), 1500000);
    expect(parseAmountInput('2 500,5'), 2500.5);
    expect(parseAmountInput('.5'), 0.5);
    expect(parseAmountInput('5.'), 5);
    expect(parseAmountInput(''), isNull);
    expect(parseAmountInput('1,2,3'), isNull);
    expect(parseAmountInput('-5'), isNull);
  });

  test('formatAmountInput fills a field', () {
    expect(formatAmountInput(1500000), '1 500 000');
    expect(formatAmountInput(450), '450');
    expect(formatAmountInput(1500.5), '1 500,5');
    expect(formatAmountInput(7.25), '7,25');
    expect(formatAmountInput(1e-7), '1e-7');
  });
}
