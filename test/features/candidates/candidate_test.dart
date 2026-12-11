import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate_form_rules.dart';

void main() {
  test('an application from the list, blanks read as missing', () {
    final candidate = Candidate.fromJson(const {
      'id': 77,
      'fullName': ' Фарход Ализода ',
      'phoneNumber': '+992900002222',
      'parentPhoneNumber': '',
      'age': 14,
      'courseName': 'Английский',
      'preferredTime': 3,
      'knowledgeLevel': 9,
      'status': 3,
      'howFoundUs': ' ',
      'createdAt': '2026-11-07T05:10:00+00:00',
    });

    expect(candidate.fullName, 'Фарход Ализода');
    expect(candidate.parentPhoneNumber, isNull);
    expect(candidate.preferredTime, PreferredTime.evening);
    expect(candidate.knowledgeLevel, isNull);
    expect(candidate.status, CandidateStatus.trial);
    expect(candidate.howFoundUs, isNull);
    // 05:10 UTC is 10:10 in Dushanbe.
    expect(candidate.createdAt?.hour, 10);
  });

  test('an unknown status reads as new, a zero age as none', () {
    final candidate = Candidate.fromJson(const {
      'id': 1,
      'fullName': 'A',
      'status': 42,
      'age': 0,
    });
    expect(candidate.status, CandidateStatus.fresh);
    expect(candidate.age, isNull);
  });

  test('the form checks what the server checks', () {
    expect(CandidateFormRules.validName(' А '), isFalse);
    expect(CandidateFormRules.validName('Али'), isTrue);
    expect(CandidateFormRules.validPhone('+992 90 000-22-22'), isTrue);
    expect(CandidateFormRules.validPhone('900002222'), isTrue);
    expect(CandidateFormRules.validPhone('12345'), isFalse);
    expect(CandidateFormRules.validOptionalPhone(''), isTrue);
    expect(CandidateFormRules.validOptionalPhone('12'), isFalse);
    expect(CandidateFormRules.age('5'), isNull);
    expect(CandidateFormRules.age('14'), 14);
    expect(CandidateFormRules.age('101'), isNull);
  });
}
