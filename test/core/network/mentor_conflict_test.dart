import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/mentor_conflict.dart';

DioException _failure(int status, Object? body) {
  final options = RequestOptions(path: '/api/Journal/lesson/1');
  return DioException(
    requestOptions: options,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: status,
      data: body,
    ),
  );
}

const _conflictBody = {
  'statusCode': 409,
  'message': 'Учитель занят',
  'code': 'MENTOR_TIME_CONFLICT',
  'data': {
    'mentorConflicts': [
      {
        'date': '2026-11-05T00:00:00Z',
        'mentorId': 12,
        'mentorName': 'Рахимова М.',
        'groupId': 88,
        'groupName': 'Кластер 5 — Химия (гр. Б)',
        'startTime': '14:00:00',
        'endTime': '15:30:00',
      },
    ],
  },
};

void main() {
  group('ApiException', () {
    test('keeps the code and the data of the answer', () {
      final error = ApiException.fromDio(_failure(409, _conflictBody));

      expect(error.statusCode, 409);
      expect(error.code, 'MENTOR_TIME_CONFLICT');
      expect(error.data, isA<Map<dynamic, dynamic>>());
    });
  });

  group('MentorConflict', () {
    test('is recognised only as a 409 with the conflict code', () {
      expect(
        ApiException.fromDio(_failure(409, _conflictBody)).isMentorTimeConflict,
        isTrue,
      );
      expect(
        ApiException.fromDio(_failure(400, _conflictBody)).isMentorTimeConflict,
        isFalse,
      );
      expect(
        ApiException.fromDio(
          _failure(409, {'code': 'PAYROLL_LOCKED'}),
        ).isMentorTimeConflict,
        isFalse,
      );
    });

    test('reads the clashing lessons from data.mentorConflicts', () {
      final conflicts = ApiException.fromDio(
        _failure(409, _conflictBody),
      ).mentorConflicts;

      expect(conflicts, hasLength(1));
      expect(conflicts.single.mentorName, 'Рахимова М.');
      expect(conflicts.single.groupName, 'Кластер 5 — Химия (гр. Б)');
      expect(conflicts.single.startTime, '14:00:00');
      expect(conflicts.single.endTime, '15:30:00');
    });

    test('is empty when the answer has no list', () {
      final error = ApiException.fromDio(
        _failure(409, {'code': 'MENTOR_TIME_CONFLICT', 'message': 'текст'}),
      );

      expect(error.mentorConflicts, isEmpty);
    });
  });
}
