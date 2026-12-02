import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';

// Fixed days far from now, so the tests do not depend on the clock.
final _past = parseDate('2020-01-15');
final _future = parseDate('2099-01-15');

JournalDay _day({
  DateTime? date,
  bool canEdit = true,
  bool canSetHeld = true,
}) => JournalDay(
  lessonId: 1,
  groupName: 'FL-01',
  date: date ?? _past,
  weekday: null,
  type: LessonType.fromValue(null),
  status: LessonStatus.fromValue(null),
  canEdit: canEdit,
  canSetHeld: canSetHeld,
  students: const [],
);

/// Runs [rule] inside `build` of a consumer, as the screens do, with this role and subscription.
Future<bool> _check(
  WidgetTester tester,
  bool Function(WidgetRef ref) rule, {
  Role? role = Role.mentor,
  bool readOnly = false,
}) async {
  late bool result;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentRoleProvider.overrideWithValue(role),
        isReadOnlyProvider.overrideWithValue(readOnly),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          result = rule(ref);
          return const SizedBox();
        },
      ),
    ),
  );
  return result;
}

void main() {
  group('isLessonEditable', () {
    bool editable(WidgetRef ref, {bool canEdit = true, bool future = false}) =>
        isLessonEditable(ref, canEdit: canEdit, isInFuture: future);

    testWidgets('mentor edits a lesson the server allows', (tester) async {
      expect(await _check(tester, editable), isTrue);
    });

    testWidgets('server says no', (tester) async {
      expect(
        await _check(tester, (ref) => editable(ref, canEdit: false)),
        isFalse,
      );
    });

    testWidgets('a future lesson is only shown', (tester) async {
      expect(
        await _check(tester, (ref) => editable(ref, future: true)),
        isFalse,
      );
    });

    testWidgets('paused subscription locks it', (tester) async {
      expect(await _check(tester, editable, readOnly: true), isFalse);
    });

    testWidgets('roles without journal:edit cannot edit', (tester) async {
      expect(await _check(tester, editable, role: Role.student), isFalse);
      expect(await _check(tester, editable, role: Role.user), isFalse);
      expect(await _check(tester, editable, role: null), isFalse);
    });

    testWidgets('manager and admin can edit', (tester) async {
      expect(await _check(tester, editable, role: Role.manager), isTrue);
      expect(await _check(tester, editable, role: Role.admin), isTrue);
    });

    testWidgets('isJournalEditable reads canEdit and the date of the day', (
      tester,
    ) async {
      expect(
        await _check(tester, (ref) => isJournalEditable(ref, _day())),
        isTrue,
      );
      expect(
        await _check(
          tester,
          (ref) => isJournalEditable(ref, _day(date: _future)),
        ),
        isFalse,
      );
      expect(
        await _check(
          tester,
          (ref) => isJournalEditable(ref, _day(canEdit: false)),
        ),
        isFalse,
      );
    });
  });

  group('canCancelJournalLesson', () {
    Future<bool> cancel(
      WidgetTester tester,
      JournalDay day, {
      Role role = Role.mentor,
      bool readOnly = false,
    }) => _check(
      tester,
      (ref) => canCancelJournalLesson(ref, day),
      role: role,
      readOnly: readOnly,
    );

    testWidgets('mentor cancels a future lesson and a lesson today', (
      tester,
    ) async {
      expect(await cancel(tester, _day(date: _future)), isTrue);
      expect(
        await cancel(tester, _day(date: parseDate(dushanbeToday()))),
        isTrue,
      );
    });

    testWidgets('a past lesson only for roles with schedule:edit-past', (
      tester,
    ) async {
      expect(await cancel(tester, _day()), isFalse);
      expect(await cancel(tester, _day(), role: Role.admin), isFalse);
      expect(await cancel(tester, _day(), role: Role.manager), isTrue);
      expect(await cancel(tester, _day(), role: Role.superAdmin), isTrue);
    });

    testWidgets('never when the server, the role or the subscription says no', (
      tester,
    ) async {
      final future = _day(date: _future);
      expect(
        await cancel(tester, _day(date: _future, canEdit: false)),
        isFalse,
      );
      expect(await cancel(tester, future, role: Role.student), isFalse);
      expect(await cancel(tester, future, readOnly: true), isFalse);
      expect(
        await cancel(tester, _day(), role: Role.manager, readOnly: true),
        isFalse,
      );
    });
  });

  group('canSetJournalHeld', () {
    Future<bool> held(
      WidgetTester tester,
      JournalDay day, {
      Role role = Role.mentor,
      bool readOnly = false,
    }) => _check(
      tester,
      (ref) => canSetJournalHeld(ref, day),
      role: role,
      readOnly: readOnly,
    );

    testWidgets('mentor marks a past lesson the server allows', (tester) async {
      expect(await held(tester, _day()), isTrue);
    });

    testWidgets('not when the server says no or the lesson is ahead', (
      tester,
    ) async {
      expect(await held(tester, _day(canSetHeld: false)), isFalse);
      expect(await held(tester, _day(date: _future)), isFalse);
    });

    testWidgets('not for a student or with a paused subscription', (
      tester,
    ) async {
      expect(await held(tester, _day(), role: Role.student), isFalse);
      expect(await held(tester, _day(), readOnly: true), isFalse);
    });
  });
}
