import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_form.dart';
import 'package:nizom_crm_mobile/features/mentors/data/mentors_repository.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_form.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/data/payroll_contracts_repository.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';

import '../../support/fake_http_adapter.dart';

Map<String, String> _fields(RequestOptions request) =>
    Map.fromEntries((request.data as FormData).fields);

const _employeeForm = EmployeeForm(
  fullName: 'Назаров Рустам',
  phone: '992900123456',
  address: 'Душанбе',
  role: Role.admin,
  gender: Gender.male,
);

void main() {
  group('Employee and MentorProfile', () {
    test('an employee reads the role by its name and the phone key', () {
      final employee = Employee.fromJson({
        'id': 4,
        'fullName': 'Назаров Рустам',
        'phoneNumber': '992900123456',
        'role': 'Manager',
        'imagePath': '',
      });
      expect(employee.role, Role.manager);
      expect(employee.phone, '992900123456');
      expect(employee.imageUrl, isNull);
      expect(Employee.fromJson({'id': 1, 'role': 'Nobody'}).role, isNull);
    });

    test('a person has a document when the path is not blank', () {
      const blank = {'id': 1, 'document': '  '};
      const some = {'id': 1, 'document': '/uploads/documents/a.pdf'};
      expect(
        MentorProfile.fromJson(some).documentPath,
        '/uploads/documents/a.pdf',
      );
      expect(MentorProfile.fromJson(blank).documentPath, isNull);
      expect(MentorProfile.fromJson({'id': 1}).documentPath, isNull);
      expect(
        StudentProfileDetail.fromJson(some).documentPath,
        '/uploads/documents/a.pdf',
      );
      expect(StudentProfileDetail.fromJson(blank).documentPath, isNull);
      expect(
        Employee.fromJson({'id': 1, 'documentPath': '/uploads/b.docx'})
            .documentPath,
        '/uploads/b.docx',
      );
    });

    test('a contract rate may come as a string or a number', () {
      final contract = PayrollContract.fromJson({
        'id': 1,
        'effectiveFrom': '2026-11-01',
        'components': [
          {'kind': 0, 'rate': '1500.5'},
          {'kind': 2},
        ],
      });
      expect(contract.components.first.rate, 1500.5);
      expect(contract.components.last.rate, 0);
    });
  });

  group('EmployeesRepository', () {
    test('create sends the form fields and the branch', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      await EmployeesRepository(fakeDio(adapter))
          .create(_employeeForm, centerId: 3);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/Employees');
      expect(_fields(request)['CenterId'], '3');
      expect(_fields(request)['Role'], '0');
    });

    test('update leaves the role out while it stays the same', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      final repository = EmployeesRepository(fakeDio(adapter));
      await repository.update(9, _employeeForm, previousRole: Role.admin);
      await repository.update(9, _employeeForm, previousRole: Role.user);
      final same = adapter.requests.first;
      final changed = adapter.requests.last;
      expect(same.method, 'PUT');
      expect(_fields(same)['Id'], '9');
      expect(_fields(same).containsKey('Role'), isFalse);
      expect(_fields(changed)['Role'], '0');
    });

    test('page and delete go to their paths', () async {
      final adapter = FakeHttpAdapter((request) async {
        if (request.method == 'GET') {
          return jsonBody({
            'pageNumber': 1,
            'pageSize': 20,
            'totalPages': 1,
            'totalRecords': 0,
            'data': <Object>[],
          });
        }
        return jsonBody({'data': null});
      });
      final repository = EmployeesRepository(fakeDio(adapter));
      await repository.getPage(pageNumber: 1, pageSize: 20, search: 'Ру');
      await repository.delete(9);
      expect(adapter.requests.first.queryParameters['search'], 'Ру');
      expect(adapter.requests.last.method, 'DELETE');
      expect(adapter.requests.last.path, '/Employees/9');
    });

    test('a missing employee is a 404', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      await expectLater(
        EmployeesRepository(fakeDio(adapter)).getById(7),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
      );
    });
  });

  group('MentorsRepository', () {
    const form = MentorForm(
      fullName: 'Рахимов Фируз',
      phone: '992900123456',
      gender: Gender.male,
    );

    test(
      'update names the teacher in the query and the branch in the body',
      () async {
        final adapter = FakeHttpAdapter.json({'data': null});
        await MentorsRepository(fakeDio(adapter)).update(5, form, centerId: 3);
        final request = adapter.requests.single;
        expect(request.method, 'PUT');
        expect(request.path, '/Mentor');
        expect(request.queryParameters, {'id': 5});
        expect(_fields(request)['CenterId'], '3');
      },
    );

    test('delete, photo and document use their own query keys', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      final repository = MentorsRepository(fakeDio(adapter));
      await repository.delete(5);
      await repository.updatePhoto(5, [1, 2], 'a.jpg');
      await repository.updateDocument(5, [1, 2], 'a.pdf');
      final paths = adapter.requests.map((r) => r.path).toList();
      expect(paths, ['/Mentor', '/Mentor/profile-image', '/Mentor/document']);
      expect(adapter.requests[0].queryParameters, {'id': 5});
      expect(adapter.requests[1].queryParameters, {'id': 5});
      expect(adapter.requests[2].queryParameters, {'mentorId': 5});
      expect(
        (adapter.requests[1].data as FormData).files.single.key,
        'profileImage',
      );
      expect(
        (adapter.requests[2].data as FormData).files.single.key,
        'documentFile',
      );
    });
  });

  group('PayrollContractsRepository', () {
    test('delete and update go to the version', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      final repository = PayrollContractsRepository(fakeDio(adapter));
      await repository.delete(41);
      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.path, '/PayrollContract/41');
    });

    test('a 409 on a closed month keeps the server text', () async {
      final adapter = FakeHttpAdapter.json({
        'message': 'Месяц уже утверждён.',
      }, statusCode: 409);
      await expectLater(
        PayrollContractsRepository(fakeDio(adapter)).delete(41),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'status', 409)
              .having((e) => e.serverMessage, 'message', isNotNull),
        ),
      );
    });
  });
}
