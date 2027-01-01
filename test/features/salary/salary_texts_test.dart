import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_event.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_event_text.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_line_text.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import 'support/salary_samples.dart';

final _l10n = AppLocalizationsRu();

void main() {
  group('how a line came to be', () {
    PayrollLine line(int kind, [Map<String, Object?> extra = const {}]) =>
        PayrollLine.fromJson(lineJson(kind: kind, extra: extra));

    test('each kind of pay has its own formula', () {
      const half = {'quantity': 22, 'base': 26, 'rate': 3000};
      expect(line(0, half).details(_l10n), '22 из 26 дн. × ${formatTjs(3000)}');
      expect(
        line(0, {...half, 'fixedByWorkedDays': true}).details(_l10n),
        '22 из 26 раб. дн. × ${formatTjs(3000)}',
      );
      expect(
        line(1, {'quantity': 20, 'rate': 150}).details(_l10n),
        '20 дн. × 150\u00A0TJS',
      );
      expect(
        line(2, {'quantity': 12.5, 'rate': 40}).details(_l10n),
        '12,5 ч × 40\u00A0TJS',
      );
      expect(
        line(3, {'quantity': 7, 'rate': 50}).details(_l10n),
        '7 ур. × 50\u00A0TJS',
      );
      expect(
        line(4, {'quantity': 7, 'base': 8, 'rate': 900}).details(_l10n),
        '7 из 8 ур. × 900\u00A0TJS',
      );
      expect(
        line(5, {
          'quantity': 7,
          'base': 8,
          'rate': 40,
          'baseAmount': 5000,
        }).details(_l10n),
        '40% от ${formatTjs(5000)} · 7 из 8 ур.',
      );
    });

    test('an older server says less: no formula out of holes', () {
      expect(line(0, {'quantity': null}).details(_l10n), isEmpty);
      expect(line(0, {'base': null}).details(_l10n), isEmpty);
      expect(line(5, {'baseAmount': null}).details(_l10n), isEmpty);
    });

    test('a part of the month names its days', () {
      expect(
        line(3, {
          'quantity': 7,
          'rate': 50,
          'periodTo': '2026-08-15T00:00:00',
        }).details(_l10n),
        '7 ур. × 50\u00A0TJS · 01.08.2026 — 15.08.2026',
      );
    });

    test('the title: the kind and the group, or the month paid late', () {
      expect(
        line(5, {'groupName': 'IELTS-2'}).title(_l10n),
        'Процент · IELTS-2',
      );
      expect(
        line(5, {
          'groupName': 'IELTS-2',
          'sourceMonth': 7,
          'sourceYear': 2026,
        }).title(_l10n),
        'Оплата за 07.2026 · IELTS-2',
      );
    });
  });

  group('the history', () {
    PayrollEvent event(int kind, [Map<String, Object?> extra = const {}]) =>
        PayrollEvent.fromJson({'kind': kind, ...extra});

    test('a step says its sum', () {
      expect(
        event(0, {'amount': 3400}).title(_l10n),
        'Рассчитано · ${formatTjs(3400)}',
      );
      expect(event(3).title(_l10n), 'Выплачено');
      expect(event(2, {'amount': 5}).title(_l10n), 'Утверждение снято');
    });

    test('a correction says what it was and what it is', () {
      expect(
        event(4, {'adjustmentType': 0, 'amount': 400}).title(_l10n),
        'Добавлено: Премия 400\u00A0TJS',
      );
      expect(
        event(5, {
          'adjustmentType': 0,
          'previousAmount': 400,
          'amount': 500,
        }).title(_l10n),
        'Изменено: Премия 400\u00A0TJS → 500\u00A0TJS',
      );
      expect(
        event(5, {
          'adjustmentType': 1,
          'previousAmount': 400,
          'amount': 400,
        }).title(_l10n),
        'Изменено: Штраф 400\u00A0TJS',
      );
      expect(event(6).title(_l10n), 'Удалено: Другое');
    });

    test('who, when and why; nothing out of an empty event', () {
      expect(
        event(4, {
          'userName': 'Карим',
          'at': '2026-08-31T09:05:00Z',
          'reason': 'За замену',
        }).meta,
        'Карим · 31.08.2026 14:05\nЗа замену',
      );
      expect(event(0).meta, isEmpty);
    });
  });

  group('days in one line', () {
    List<DateTime> days(List<(int, int)> list) => [
      for (final (month, day) in list) DateTime(2026, month, day),
    ];

    test('the month is said once, after its last day', () {
      expect(
        salaryDays(_l10n, days([(11, 11), (11, 4), (11, 6)])),
        '4, 6, 11\u00A0нояб',
      );
      expect(
        salaryDays(_l10n, days([(10, 30), (11, 2)])),
        '30\u00A0окт, 2\u00A0нояб',
      );
    });

    test('two lessons of a day are one day; the rest is counted', () {
      expect(salaryDays(_l10n, days([(11, 4), (11, 4)])), '4\u00A0нояб');
      expect(
        salaryDays(_l10n, days([for (var d = 1; d <= 9; d++) (11, d)])),
        '1, 2, 3, 4, 5, 6\u00A0нояб и ещё 3',
      );
      expect(salaryDays(_l10n, const []), isEmpty);
    });

    test('from the first to the last', () {
      final first = DateTime(2026, 11, 4);
      final last = DateTime(2026, 11, 18);
      expect(salaryDaySpan(_l10n, first, last), '4\u00A0нояб — 18\u00A0нояб');
      expect(salaryDaySpan(_l10n, first, first), '4\u00A0нояб');
      expect(salaryDaySpan(_l10n, null, last), '18\u00A0нояб');
      expect(salaryDaySpan(_l10n, null, null), isEmpty);
    });
  });

  test('under the sum: paid and how, approved and waiting, or nothing', () {
    final day = DateTime(2026, 9, 5);
    expect(
      salaryPayoutCaption(
        _l10n,
        approvedDate: DateTime(2026, 9),
        paidDate: day,
        method: PaymentMethod.cash,
      ),
      'Выплачено 05.09.2026 · Наличными',
    );
    expect(
      salaryPayoutCaption(_l10n, approvedDate: day),
      'Утверждено 05.09.2026 · ждёт выплаты',
    );
    expect(salaryPayoutCaption(_l10n), isNull);
  });
}
