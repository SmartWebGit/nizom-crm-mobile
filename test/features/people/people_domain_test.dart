import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_form.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_roles.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/document_kind.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_form.dart';

void main() {
  group('documentKind', () {
    String ext(List<int> head) =>
        documentKind(Uint8List.fromList([...head, 0, 0])).extension;

    test(
      'knows a pdf, a png, a jpg, a docx and a doc by their first bytes',
      () {
        expect(ext([0x25, 0x50, 0x44, 0x46]), 'pdf');
        expect(ext([0x89, 0x50, 0x4E, 0x47]), 'png');
        expect(ext([0xFF, 0xD8, 0xFF]), 'jpg');
        expect(ext([0x50, 0x4B, 0x03, 0x04]), 'docx');
        expect(ext([0xD0, 0xCF, 0x11, 0xE0]), 'doc');
      },
    );

    test('anything else, and an empty file, is a plain binary', () {
      expect(ext([1, 2, 3]), 'bin');
      expect(documentKind(Uint8List(0)).extension, 'bin');
    });
  });

  group('EmployeeRoles', () {
    test('a person works only with the roles below their own', () {
      expect(EmployeeRoles.below(Role.superAdmin), EmployeeRoles.all);
      expect(EmployeeRoles.below(Role.manager), [Role.admin, Role.user]);
      expect(EmployeeRoles.below(Role.admin), [Role.user]);
      expect(EmployeeRoles.below(Role.mentor), isEmpty);
      expect(EmployeeRoles.below(null), isEmpty);
    });

    test('mayManage: not oneself\'s level, not a senior', () {
      expect(EmployeeRoles.mayManage(Role.manager, Role.admin), isTrue);
      expect(EmployeeRoles.mayManage(Role.manager, Role.manager), isFalse);
      expect(EmployeeRoles.mayManage(Role.admin, Role.manager), isFalse);
      expect(EmployeeRoles.mayManage(Role.admin, null), isFalse);
    });

    test('the server takes the role as a number', () {
      expect(EmployeeRoles.apiValue(Role.admin), 0);
      expect(EmployeeRoles.apiValue(Role.manager), 1);
      expect(EmployeeRoles.apiValue(Role.user), 5);
    });
  });

  group('forms', () {
    test('a new employee sends the role number and the branch', () {
      final fields = Map.fromEntries(
        const EmployeeForm(
          fullName: ' Назаров Рустам ',
          phone: '+992 90 012-34-56',
          address: ' Душанбе ',
          role: Role.admin,
          gender: Gender.male,
        ).toFields(centerId: 3),
      );
      expect(fields['FullName'], 'Назаров Рустам');
      expect(fields['Address'], 'Душанбе');
      expect(fields['Role'], '0');
      expect(fields['CenterId'], '3');
      expect(fields.containsKey('Id'), isFalse);
      expect(fields.containsKey('ActiveStatus'), isFalse);
    });

    test('an edit names the employee and sends the status, not the branch', () {
      final fields = Map.fromEntries(
        const EmployeeForm(
          fullName: 'Назаров Рустам',
          phone: '992900123456',
          address: 'Душанбе',
          role: Role.user,
          gender: Gender.male,
          activeStatus: GroupStatus.active,
        ).toFields(id: 9, centerId: 3),
      );
      expect(fields['Id'], '9');
      expect(fields['Role'], '5');
      expect(fields.containsKey('CenterId'), isFalse);
      expect(fields['ActiveStatus'], isNotNull);
    });

    test('the address is required for an employee, not for a mentor', () {
      expect(EmployeeFormRules.validAddress('  '), isFalse);
      expect(EmployeeFormRules.validAddress('Душанбе'), isTrue);
      expect(EmployeeFormRules.validAddress('я' * 201), isFalse);
      expect(MentorFormRules.validExperience(''), isTrue);
      expect(MentorFormRules.validExperience('81'), isFalse);
      expect(MentorFormRules.parseExperience('12'), 12);
    });
  });
}
