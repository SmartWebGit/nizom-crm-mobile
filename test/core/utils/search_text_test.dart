import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/utils/search_text.dart';

void main() {
  test('a phone goes to the server as bare digits, a name as it is', () {
    expect(personSearchText('+992 90 012-34-56'), '992900123456');
    expect(personSearchText(' (90) 012 '), '90012');
    expect(personSearchText('900123456'), '900123456');
    expect(personSearchText('  Каримов Али '), 'Каримов Али');
    // Letters and digits together are a name of a street or a group, not a phone.
    expect(personSearchText('Рудаки 12'), 'Рудаки 12');
    // Nothing but signs: there is no number to look for.
    expect(personSearchText('+'), '+');
    expect(personSearchText('--'), '--');
  });

  test('a name is found in any case, by a part of it', () {
    expect(matchesSearch('Должники месяца', 'ДОЛЖ'), isTrue);
    expect(matchesSearch('Должники месяца', ' месяц '), isTrue);
    expect(matchesSearch('Должники месяца', 'касса'), isFalse);
    expect(matchesSearch('Должники месяца', ''), isTrue);
  });

  test('ё and the Tajik letters may be typed without their marks', () {
    expect(matchesSearch('Отчёты', 'отчет'), isTrue);
    expect(matchesSearch('Отчеты', 'отчёт'), isTrue);
    expect(matchesSearch('Гурӯҳҳо', 'гурух'), isTrue);
    expect(matchesSearch('Ҷадвал', 'чадвал'), isTrue);
    expect(matchesSearch('Қарздорон', 'карз'), isTrue);
    expect(matchesSearch('Ҳисоботи молиявӣ', 'хисоботи молияви'), isTrue);
  });
}
