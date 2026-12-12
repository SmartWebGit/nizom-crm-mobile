import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

void main() {
  final l10n = AppLocalizationsRu();
  const fallback = 'FALLBACK';

  String reason(ApiException error) =>
      formReasonMessage(l10n, error, fallback: fallback);

  group('formReasonMessage', () {
    test('a 400 or 429 with a message shows the server reason', () {
      expect(
        reason(
          const ApiException(
            kind: ApiErrorKind.badRequest,
            statusCode: 400,
            serverMessage: 'Текущий пароль указан неверно.',
          ),
        ),
        'Текущий пароль указан неверно.',
      );
      expect(
        reason(
          const ApiException(
            kind: ApiErrorKind.tooManyRequests,
            statusCode: 429,
            serverMessage: 'Заблокирован, осталось 12 мин.',
          ),
        ),
        'Заблокирован, осталось 12 мин.',
      );
    });

    test('a 400 without a message is the form fallback', () {
      expect(
        reason(
          const ApiException(
            kind: ApiErrorKind.badRequest,
            statusCode: 400,
            serverMessage: '  ',
          ),
        ),
        fallback,
      );
    });

    test('a 403 or 409 with a message shows the server reason too', () {
      for (final (kind, code) in [
        (ApiErrorKind.forbidden, 403),
        (ApiErrorKind.unknown, 409),
      ]) {
        expect(
          reason(
            ApiException(
              kind: kind,
              statusCode: code,
              serverMessage: 'Месяц уже закрыт.',
            ),
          ),
          'Месяц уже закрыт.',
        );
      }
    });

    test('other failures keep the common texts', () {
      expect(
        reason(
          const ApiException(
            kind: ApiErrorKind.server,
            statusCode: 500,
            serverMessage: 'Внутренняя ошибка сервера',
          ),
        ),
        l10n.errorServer,
      );
      expect(
        reason(const ApiException(kind: ApiErrorKind.noConnection)),
        l10n.errorNoConnection,
      );
    });
  });
}
