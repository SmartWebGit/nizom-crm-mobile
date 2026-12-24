import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/desk/data/desk_repository.dart';
import 'package:nizom_crm_mobile/features/desk/domain/staff_birthday.dart';

import '../../support/fake_http_adapter.dart';

StaffBirthday _born(String date) =>
    StaffBirthday.fromJson({'userId': 7, 'fullName': 'A', 'dateOfBirth': date});

void main() {
  test('the next birthday from today on, over the new year too', () {
    final person = _born('1996-12-24');
    expect(person.nextOn(DateTime(2026, 12, 20)), DateTime(2026, 12, 24));
    // Today is still "today", whatever the hour.
    expect(
      person.nextOn(DateTime(2026, 12, 24, 23, 59)),
      DateTime(2026, 12, 24),
    );
    expect(person.nextOn(DateTime(2026, 12, 25)), DateTime(2027, 12, 24));
    expect(
      _born('1990-01-02').nextOn(DateTime(2026, 12, 30)),
      DateTime(2027, 1, 2),
    );
  });

  test('the 29th of February is the 28th in a common year', () {
    final person = _born('2000-02-29');
    expect(person.nextOn(DateTime(2027, 2, 25)), DateTime(2027, 2, 28));
    expect(person.nextOn(DateTime(2028, 2, 25)), DateTime(2028, 2, 29));
  });

  test('without a birth date there is no day to show', () {
    expect(
      const StaffBirthday(
        userId: 7,
        fullName: 'A',
      ).nextOn(DateTime(2026, 12, 20)),
      isNull,
    );
  });

  test('the colleagues of the week come as the server lists them', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'pageNumber': 1,
      'pageSize': 20,
      'totalPages': 1,
      'totalRecords': 1,
      'data': [
        {
          'userId': 7,
          'fullName': 'Рустам Назаров',
          'dateOfBirth': '1996-12-24T00:00:00',
          'role': 'Mentor',
          'phoneNumber': '992900101039',
          'image': '',
        },
      ],
    });

    final people = await DeskRepository(fakeDio(adapter)).birthdays();

    expect(adapter.requests.single.path, '/User/upcoming-birthdays');
    expect(people.single.role, Role.mentor);
    expect(people.single.dateOfBirth, DateTime(1996, 12, 24));
    expect(people.single.imageUrl, isNull);
  });
}
