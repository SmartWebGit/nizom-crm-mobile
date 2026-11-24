import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_create.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';

void main() {
  final date = DateTime(2026, 11, 24);

  group('JournalLessonCreate.toJson', () {
    test('sends the date as YYYY-MM-DD and the times as HH:mm', () {
      final json = JournalLessonCreate(
        date: date,
        lessonType: LessonType.regular,
        startTime: const TimeOfDay(hour: 9, minute: 5),
        endTime: const TimeOfDay(hour: 10, minute: 30),
      ).toJson();

      expect(json['date'], '2026-11-24');
      expect(json['startTime'], '09:05');
      expect(json['endTime'], '10:30');
      expect(json['lessonType'], 0);
    });

    test('leaves out the times and the reason when they are not set', () {
      final json = JournalLessonCreate(
        date: date,
        lessonType: LessonType.regular,
      ).toJson();

      expect(json.containsKey('startTime'), isFalse);
      expect(json.containsKey('endTime'), isFalse);
      expect(json.containsKey('reason'), isFalse);
    });

    test('sends the reason when it is given', () {
      final json = JournalLessonCreate(
        date: DateTime(2026, 11, 1),
        lessonType: LessonType.regular,
        reason: 'Перенос по просьбе группы',
      ).toJson();

      expect(json['reason'], 'Перенос по просьбе группы');
    });

    test('trims the topic and leaves out an empty one', () {
      final trimmed = JournalLessonCreate(
        date: date,
        lessonType: LessonType.regular,
        topic: '  Виджеты  ',
      ).toJson();
      final blank = JournalLessonCreate(
        date: date,
        lessonType: LessonType.regular,
        topic: '   ',
      ).toJson();

      expect(trimmed['topic'], 'Виджеты');
      expect(blank.containsKey('topic'), isFalse);
    });

    test('sends the teacher and the conflict flag, even when empty', () {
      final json = JournalLessonCreate(
        date: date,
        lessonType: LessonType.regular,
      ).toJson();

      expect(json.containsKey('mentorId'), isTrue);
      expect(json['mentorId'], isNull);
      expect(json['confirmMentorConflict'], isFalse);
    });
  });
}
