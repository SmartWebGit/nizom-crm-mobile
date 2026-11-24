import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/past_edit_reason_field.dart';

void main() {
  final l10n = AppLocalizationsRu();

  group('validatePastEditReason', () {
    test('asks for at least 5 characters, not counting the spaces around', () {
      expect(validatePastEditReason(l10n, null), l10n.validationMinChars(5));
      expect(
        validatePastEditReason(l10n, '   abc   '),
        l10n.validationMinChars(5),
      );
      expect(validatePastEditReason(l10n, 'abcde'), isNull);
    });

    test('allows up to 500 characters and no more', () {
      expect(validatePastEditReason(l10n, 'а' * 500), isNull);
      expect(
        validatePastEditReason(l10n, 'а' * 501),
        l10n.validationMaxChars(500),
      );
    });
  });
}
