import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/student/data/student_repository.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  test('upcoming lessons: journal and planned ones, cluster subject', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': [
        {
          'lessonId': 935,
          'date': '2026-10-23',
          'startTime': '11:00:00',
          'endTime': '13:00:00',
          'groupId': 12,
          'groupName': 'Руси 01',
          'isCluster': false,
          'classroomName': 'Синфхонаи 2',
          'mentorName': 'Иванов Иван',
          'isPlanned': false,
        },
        {
          'lessonId': null,
          'date': '2026-11-09',
          'startTime': null,
          'groupId': 15,
          'groupName': 'MATH',
          'isCluster': true,
          'subjectName': 'Математика',
          'classroomName': '',
          'isPlanned': true,
        },
      ],
    });

    final lessons = await StudentRepository(fakeDio(adapter))
        .upcomingLessons(52);

    final request = adapter.requests.single;
    expect(request.path, '/Student/52/upcoming-lessons');
    expect(request.queryParameters, {'limit': 50});
    expect(lessons, hasLength(2));
    expect(lessons.first.title, 'Руси 01');
    expect(lessons.first.date, DateTime(2026, 10, 23));
    expect(lessons.last.title, 'Математика');
    expect(lessons.last.isPlanned, isTrue);
    expect(lessons.last.startTime, isNull);
    expect(lessons.last.classroomName, isNull);
  });

  test('recent lessons: homework and the own mark', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': [
        {
          'lessonId': 9120,
          'date': '2026-12-07',
          'groupId': 12,
          'groupName': 'Руси 01',
          'topic': 'Падежи',
          'homework': 'Упр. 14–16',
          'attendanceStatus': 2,
          'grade': 5,
          'bonusPoints': 1,
        },
        {'lessonId': 9088, 'groupId': 15, 'groupName': 'MATH'},
      ],
    });

    final lessons = await StudentRepository(fakeDio(adapter)).recentLessons(52);

    expect(adapter.requests.single.path, '/Student/52/recent-lessons');
    expect(adapter.requests.single.queryParameters, {'limit': 5});
    expect(lessons.first.homework, 'Упр. 14–16');
    expect(lessons.first.attendanceStatus, AttendanceStatus.late);
    expect(lessons.first.grade, 5);
    expect(lessons.last.attendanceStatus, isNull);
    expect(lessons.last.homework, isNull);
  });

  test('no data is an empty list', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200, 'data': null});
    expect(
      await StudentRepository(fakeDio(adapter)).upcomingLessons(52),
      isEmpty,
    );
  });

  test('wallet history is read page by page, by its stable kind', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': [
        {
          'id': 905,
          'amount': -300.0,
          'type': 'Ежемесячное списание',
          'typeKey': 'MonthlyCharge',
          'note': 'Списание за 10.2026, группа Руси 01',
          'createdAt': '2026-10-01T03:00:12+00:00',
          'paymentMethod': null,
          'isReversed': false,
        },
        {
          'id': 904,
          'amount': 500,
          'typeKey': 'TopUp',
          'paymentMethod': 0,
          'isReversed': true,
          'reversalReason': 'Ошибка кассира',
        },
        {'id': 903, 'amount': 30, 'typeKey': 'Mystery', 'type': 'Что-то'},
      ],
      'pageNumber': 2,
      'pageSize': 3,
      'totalPages': 4,
      'totalRecords': 11,
    });

    final page = await StudentRepository(fakeDio(adapter))
        .walletLogs(52, pageNumber: 2, pageSize: 3);

    final request = adapter.requests.single;
    expect(request.path, '/StudentAccounts/student/52/logs');
    expect(request.queryParameters, {'pageNumber': 2, 'pageSize': 3});
    expect(page.hasNextPage, isTrue);
    final charge = page.data[0];
    expect(charge.operation, WalletOperation.monthlyCharge);
    expect(charge.amount, -300);
    // 03:00 UTC is 08:00 in Dushanbe.
    expect(charge.createdAt, DateTime(2026, 10, 1, 8, 0, 12));
    final topUp = page.data[1];
    expect(topUp.operation, WalletOperation.topUp);
    expect(topUp.paymentMethod, PaymentMethod.cash);
    expect(topUp.isReversed, isTrue);
    expect(topUp.reversalReason, 'Ошибка кассира');
    expect(page.data[2].operation, WalletOperation.other);
    expect(page.data[2].type, 'Что-то');
  });

  test('every wallet kind of the docs has its own operation', () {
    expect(WalletOperation.fromKey('TopUp'), WalletOperation.topUp);
    expect(WalletOperation.fromKey('Withdraw'), WalletOperation.withdraw);
    expect(
      WalletOperation.fromKey('ClusterMonthlyCharge'),
      WalletOperation.monthlyCharge,
    );
    expect(
      WalletOperation.fromKey('ClusterDiscount'),
      WalletOperation.discount,
    );
    expect(
      WalletOperation.fromKey('BalanceClamp'),
      WalletOperation.balanceClamp,
    );
    expect(
      WalletOperation.fromKey('AntiGravity Income Reversal'),
      WalletOperation.reversal,
    );
    expect(WalletOperation.fromKey(null), WalletOperation.other);
  });

  test('a receipt comes as bytes, an empty one is "not found"', () async {
    final png = FakeHttpAdapter(
      (_) async => ResponseBody.fromBytes([137, 80, 78, 71], 200),
    );
    final bytes = await StudentRepository(fakeDio(png)).receiptImage('A B');
    expect(bytes, [137, 80, 78, 71]);
    expect(png.requests.single.path, '/OnlineReceipt/A%20B/image');

    final empty = FakeHttpAdapter((_) async => ResponseBody.fromBytes([], 200));
    await expectLater(
      StudentRepository(fakeDio(empty)).receiptImage('AB12'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiErrorKind.notFound,
        ),
      ),
    );
  });
}
