import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';

void main() {
  group('JournalLessonUpdate.toJson', () {
    test(
      'sends the lesson type, the teacher and the conflict flag when set',
      () {
        const update = JournalLessonUpdate(
          lessonType: LessonType.exam,
          mentorId: 7,
          confirmMentorConflict: true,
        );

        expect(update.toJson(), {
          'lessonType': 1,
          'mentorId': 7,
          'confirmMentorConflict': true,
        });
      },
    );

    test('leaves out what is not changed', () {
      const update = JournalLessonUpdate(topic: 'Виджеты');

      expect(update.toJson(), {'topic': 'Виджеты'});
      expect(update.toJson().containsKey('mentorId'), isFalse);
      expect(update.toJson().containsKey('lessonType'), isFalse);
    });
  });

  group('JournalLessonUpdate.isEmpty', () {
    test('is true only when nothing at all is changed', () {
      expect(const JournalLessonUpdate().isEmpty, isTrue);
      expect(const JournalLessonUpdate(mentorId: 7).isEmpty, isFalse);
      expect(
        const JournalLessonUpdate(lessonType: LessonType.exam).isEmpty,
        isFalse,
      );
    });
  });
}
