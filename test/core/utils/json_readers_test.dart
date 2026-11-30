import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

void main() {
  test('nonEmptyString trims and treats blank as not set', () {
    expect(nonEmptyString('  Ali  '), 'Ali');
    expect(nonEmptyString('   '), isNull);
    expect(nonEmptyString(''), isNull);
    expect(nonEmptyString(5), isNull);
    expect(nonEmptyString(null), isNull);
  });

  test('trimmedString never returns null', () {
    expect(trimmedString(' Бонус '), 'Бонус');
    expect(trimmedString(null), '');
    expect(trimmedString(3), '');
  });

  test('shortTime drops the seconds', () {
    expect(shortTime('18:00:00'), '18:00');
    expect(shortTime('9:00'), '9:00');
    expect(shortTime(null), '');
  });

  test('objectList keeps only the objects of a list', () {
    expect(
      objectList({
        'items': [
          {'id': 1},
          'junk',
          null,
          {'id': 2},
        ],
      }, 'items'),
      [
        {'id': 1},
        {'id': 2},
      ],
    );
    expect(objectList({'items': 'not a list'}, 'items'), isNull);
    expect(objectList({}, 'items'), isNull);
  });
}
