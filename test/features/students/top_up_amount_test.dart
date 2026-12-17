import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/students/domain/top_up_amount.dart';

void main() {
  test('reads a sum the way people type it', () {
    expect(parseTopUpAmount('250'), 250);
    expect(parseTopUpAmount('250,5'), 250.5);
    expect(parseTopUpAmount(' 1 250.50 '), 1250.5);
    expect(parseTopUpAmount('1 250'), 1250);
    expect(parseTopUpAmount('12a'), isNull);
    expect(parseTopUpAmount(''), isNull);
  });

  test('says what the server would refuse', () {
    expect(topUpAmountProblem(''), TopUpAmountProblem.empty);
    expect(topUpAmountProblem('abc'), TopUpAmountProblem.notANumber);
    expect(topUpAmountProblem('0'), TopUpAmountProblem.notPositive);
    expect(topUpAmountProblem('10,505'), TopUpAmountProblem.tooManyDecimals);
    expect(topUpAmountProblem('50000,01'), TopUpAmountProblem.tooLarge);
    expect(topUpAmountProblem('50000'), isNull);
    expect(topUpAmountProblem('0,01'), isNull);
  });

  test('a sum to type into the field', () {
    expect(topUpAmountText(450), '450');
    expect(topUpAmountText(400), '400');
    expect(topUpAmountText(450.5), '450,5');
    expect(topUpAmountText(450.25), '450,25');
    expect(topUpAmountText(12500.5), '12 500,5');
  });
}
