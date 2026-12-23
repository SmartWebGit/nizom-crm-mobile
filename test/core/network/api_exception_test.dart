import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_en.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_tg.dart';

void main() {
  final l10nRu = AppLocalizationsRu();
  final l10nEn = AppLocalizationsEn();
  final l10nTg = AppLocalizationsTg();

  group('ApiException.fromDio', () {
    test('extracts kind, status, code, serverMessage, and errors', () {
      final requestOptions = RequestOptions(path: '/test');
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 400,
          data: {
            'code': 'VALIDATION_FAILED',
            'message': 'Хатогӣ дар маълумот',
            'errors': {
              'Amount': ['Маблағ бояд мусбат бошад', 'Ҳадди ақал 10 сомонӣ'],
              'StartDate': ['Санаи оғоз ҳатмист'],
            },
          },
        ),
      );

      final exception = ApiException.fromDio(dioException);
      expect(exception.kind, ApiErrorKind.badRequest);
      expect(exception.statusCode, 400);
      expect(exception.code, 'VALIDATION_FAILED');
      expect(exception.serverMessage, 'Хатогӣ дар маълумот');
      expect(exception.errors?['Amount']?.length, 2);
      expect(exception.errors?['StartDate'], ['Санаи оғоз ҳатмист']);
    });

    test('knows when nobody can tell whether the request worked', () {
      final options = RequestOptions(path: '/test');
      ApiException answered(int? status) => ApiException.fromDio(
        DioException(
          requestOptions: options,
          response: status == null
              ? null
              : Response(requestOptions: options, statusCode: status),
        ),
      );
      for (final status in [null, 502, 503, 504]) {
        expect(answered(status).isAnswerLost, isTrue, reason: '$status');
      }
      // The server itself refused, or broke and took everything back.
      for (final status in [400, 409, 500]) {
        expect(answered(status).isAnswerLost, isFalse, reason: '$status');
      }
    });

    test('reads the JSON error of a file request sent as bytes', () {
      final requestOptions = RequestOptions(path: '/file.pdf');
      final exception = ApiException.fromDio(
        DioException(
          requestOptions: requestOptions,
          response: Response(
            requestOptions: requestOptions,
            statusCode: 400,
            data: utf8.encode(
              jsonEncode({
                'code': 'PAYROLL_CENTER_REQUIRED',
                'message': 'Выберите центр',
              }),
            ),
          ),
        ),
      );
      expect(exception.code, 'PAYROLL_CENTER_REQUIRED');
      expect(exception.serverMessage, 'Выберите центр');
    });

    test('maps 402 SUBSCRIPTION_SUSPENDED to subscriptionSuspended kind', () {
      final requestOptions = RequestOptions(path: '/test');
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 402,
          data: {'code': 'SUBSCRIPTION_SUSPENDED'},
        ),
      );

      final exception = ApiException.fromDio(dioException);
      expect(exception.kind, ApiErrorKind.subscriptionSuspended);
      expect(exception.statusCode, 402);
    });

    test('no response maps to noConnection kind', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
      );

      final exception = ApiException.fromDio(dioException);
      expect(exception.kind, ApiErrorKind.noConnection);
    });
  });

  group('api_exception_l10n mapping priority', () {
    test('specific ERROR_CODE_MESSAGES override raw serverMessage', () {
      const exception = ApiException(
        kind: ApiErrorKind.badRequest,
        statusCode: 400,
        code: 'PAYROLL_LOCKED',
        serverMessage: 'Raw Tajik message from backend: Моҳ баста шудааст',
      );

      // In Russian
      expect(exception.message(l10nRu), l10nRu.errorPayrollLocked);
      // In English
      expect(exception.message(l10nEn), l10nEn.errorPayrollLocked);
      // In Tajik
      expect(exception.message(l10nTg), l10nTg.errorPayrollLocked);
    });

    test('all 7 ERROR_CODE_MESSAGES map to localized strings', () {
      final codes = {
        'PAYROLL_LOCKED': l10nRu.errorPayrollLocked,
        'PAYROLL_CENTER_REQUIRED': l10nRu.errorPayrollCenterRequired,
        'PAYROLL_LINE_NOT_FOUND': l10nRu.errorPayrollLineNotFound,
        'MENTOR_NO_CONTRACT': l10nRu.errorMentorNoContract,
        'MENTOR_LAST_TEACHER': l10nRu.errorMentorLastTeacher,
        'PAST_EDIT_FORBIDDEN': l10nRu.errorPastEditForbidden,
        'PAST_EDIT_REASON_REQUIRED': l10nRu.errorPastEditReasonRequired,
      };

      for (final entry in codes.entries) {
        final ex = ApiException(
          kind: ApiErrorKind.badRequest,
          code: entry.key,
          serverMessage: 'raw message',
        );
        expect(ex.message(l10nRu), entry.value);
      }
    });

    test('unknown code falls back to raw serverMessage if present', () {
      const exception = ApiException(
        kind: ApiErrorKind.badRequest,
        statusCode: 400,
        code: 'SOME_UNKNOWN_CODE',
        serverMessage: 'Паёми мушаххаси хатогӣ аз сервер',
      );

      expect(exception.message(l10nRu), 'Паёми мушаххаси хатогӣ аз сервер');
    });

    test(
      'no code and no serverMessage falls back to kind-based localized text',
      () {
        const notFound = ApiException(
          kind: ApiErrorKind.notFound,
          statusCode: 404,
        );
        expect(notFound.message(l10nRu), l10nRu.errorNotFound);

        const forbidden = ApiException(
          kind: ApiErrorKind.forbidden,
          statusCode: 403,
        );
        expect(forbidden.message(l10nRu), l10nRu.errorForbidden);

        const noConn = ApiException(
          kind: ApiErrorKind.noConnection,
          serverMessage: 'ignored server message',
        );
        expect(noConn.message(l10nRu), l10nRu.errorNoConnection);
      },
    );
  });

  group('formErrorMessage', () {
    final l10n = AppLocalizationsRu();
    const fallback = 'Не удалось сохранить';

    test('connection, server and rights problems get the common text', () {
      expect(
        formErrorMessage(
          l10n,
          const ApiException(kind: ApiErrorKind.noConnection),
          fallback: fallback,
        ),
        l10n.errorNoConnection,
      );
      expect(
        formErrorMessage(
          l10n,
          const ApiException(kind: ApiErrorKind.server, statusCode: 500),
          fallback: fallback,
        ),
        l10n.errorServer,
      );
      expect(
        formErrorMessage(
          l10n,
          const ApiException(kind: ApiErrorKind.forbidden, statusCode: 403),
          fallback: fallback,
        ),
        l10n.errorForbidden,
      );
    });

    test('a refused value gets the form\'s own words, not the raw message', () {
      expect(
        formErrorMessage(
          l10n,
          const ApiException(
            kind: ApiErrorKind.validation,
            statusCode: 400,
            serverMessage: 'Почта аллакай истифода шудааст',
          ),
          fallback: fallback,
        ),
        fallback,
      );
      expect(
        formErrorMessage(l10n, StateError('x'), fallback: fallback),
        fallback,
      );
    });
  });
}
