import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp_label.dart';

import '../../features/journal/support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

void main() {
  group('AuditStamp.tryParse', () {
    test('is null when there is no block', () {
      expect(AuditStamp.tryParse(null), isNull);
      expect(AuditStamp.tryParse('x'), isNull);
    });

    test('reads names, sources and Dushanbe times', () {
      final stamp = AuditStamp.tryParse(sampleAuditJson())!;
      expect(stamp.createdBy, 'Али Каримов');
      expect(stamp.createdAt, DateTime(2026, 10, 27, 14));
      expect(stamp.createdSource, AuditSource.user);
      expect(stamp.updatedBy, 'Али Каримов');
      expect(stamp.updatedAt, DateTime(2026, 10, 27, 15, 25));
      expect(stamp.updatedSource, AuditSource.user);
    });

    test('a missing person with the source System is the system', () {
      final stamp = AuditStamp.tryParse({
        'updatedBy': null,
        'updatedBySource': 'System',
        'updatedAt': '2026-10-27T10:25:00Z',
      })!;
      expect(stamp.updatedBy, isNull);
      expect(stamp.updatedSource, AuditSource.system);
    });

    test('a source nobody knows is "unknown", not an error', () {
      final stamp = AuditStamp.tryParse({'updatedBySource': 'Robot'})!;
      expect(stamp.updatedSource, AuditSource.unknown);
    });

    test('a blank name is no name', () {
      final stamp = AuditStamp.tryParse({
        'updatedBy': {'id': 1, 'name': '   '},
      })!;
      expect(stamp.updatedBy, isNull);
    });
  });

  group('AuditStamp.updatedLabel', () {
    test('says who and when', () {
      final stamp = AuditStamp.tryParse(sampleAuditJson())!;
      expect(stamp.updatedLabel(_l10n), 'Изменено: Али Каримов, 27.10.2026 15:25');
    });

    test('says "system" when nobody did it', () {
      final stamp = AuditStamp.tryParse({
        'updatedBy': null,
        'updatedBySource': 'System',
        'updatedAt': '2026-10-27T10:25:00Z',
      })!;
      expect(
        stamp.updatedLabel(_l10n),
        'Изменено: система, 27.10.2026 15:25',
      );
    });

    test('gives only the date for an old row without an author', () {
      final stamp = AuditStamp.tryParse({
        'updatedAt': '2026-09-01T10:00:00Z',
        'updatedBySource': 'Unknown',
      })!;
      expect(stamp.updatedLabel(_l10n), 'Изменено: 01.09.2026 15:00');
    });

    test('says nothing when it knows neither a person nor a date', () {
      final stamp = AuditStamp.tryParse({'updatedBySource': 'Unknown'})!;
      expect(stamp.updatedLabel(_l10n), isNull);
    });
  });
}
