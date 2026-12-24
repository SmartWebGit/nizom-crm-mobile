import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/phone.dart';

void main() {
  group('normalizePhone', () {
    test("normalizes '+992 90 012-34-56' -> '+992900123456'", () {
      expect(normalizePhone('+992 90 012-34-56'), '+992900123456');
    });

    test("leaves 9 digits '900123456' as '900123456'", () {
      expect(normalizePhone('900123456'), '900123456');
      expect(normalizePhone(' (900) 12-34-56 '), '900123456');
      expect(normalizePhone(''), '');
    });
  });

  test('a messenger gets digits with the country code', () {
    expect(internationalDigits('+992 90 012-34-56'), '992900123456');
    expect(internationalDigits('900123456'), '992900123456');
    expect(internationalDigits('+7 912 345-67-89'), '79123456789');
  });

  group('maskPhoneNumber & hidePhoneNumber', () {
    test('maskPhoneNumber keeps first 2 and last 2 digits', () {
      expect(maskPhoneNumber('+992900101004'), '+99********04');
      expect(maskPhoneNumber('900101004'), '90*****04');
      // Pass-through when already masked
      expect(maskPhoneNumber('+99********04'), '+99********04');
    });

    test('hidePhoneNumber returns dash on empty or null input', () {
      expect(hidePhoneNumber(null, studentId: 10), '—');
      expect(hidePhoneNumber('', studentId: 10), '—');
      expect(hidePhoneNumber('   ', studentId: 10), '—');
    });

    test('hidePhoneNumber shows full number for own profile', () {
      expect(
        hidePhoneNumber(
          '+992900101004',
          studentId: 42,
          currentRole: Role.student,
          currentUserId: '42',
        ),
        '+992900101004',
      );
    });

    test('hidePhoneNumber masks classmate numbers for Student role', () {
      expect(
        hidePhoneNumber(
          '+992900101004',
          studentId: 99,
          currentRole: Role.student,
          currentUserId: '42',
        ),
        '+99********04',
      );
    });

    test('hidePhoneNumber shows full number for staff roles (Admin, Manager, SuperAdmin)', () {
      expect(
        hidePhoneNumber(
          '+992900101004',
          studentId: 99,
          currentRole: Role.admin,
          currentUserId: '1',
        ),
        '+992900101004',
      );

      expect(
        hidePhoneNumber(
          '+992900101004',
          studentId: 99,
          currentRole: Role.manager,
          currentUserId: '2',
        ),
        '+992900101004',
      );

      expect(
        hidePhoneNumber(
          '+992900101004',
          studentId: 99,
          currentRole: Role.superAdmin,
          currentUserId: '3',
        ),
        '+992900101004',
      );
    });
  });
}
