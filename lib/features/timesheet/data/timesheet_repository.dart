import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_forms.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';

final timesheetRepositoryProvider = Provider<TimesheetRepository>(
  (ref) => TimesheetRepository(ref.watch(dioProvider)),
);

/// `/api/Timesheet` (`nizom-docs/api/timesheet.md`). Roles: SuperAdmin and Manager; a Manager works
/// in their own branch, a SuperAdmin names it in [centerId] where the server asks for it.
class TimesheetRepository {
  TimesheetRepository(this._dio);

  final Dio _dio;

  /// `GET /Timesheet`: the branch's people with their days of the month.
  Future<TimesheetMonth> month({
    required int year,
    required int month,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Timesheet',
        queryParameters: {'year': year, 'month': month, 'centerId': ?centerId},
      );
      return response.dataObject(
        TimesheetMonth.fromJson,
        missing: const ApiException(
          kind: ApiErrorKind.notFound,
          statusCode: 404,
        ),
      );
    });
  }

  /// `POST /Export/timesheet`: the month's timesheet in two sheets, the summary and the days
  /// (Manager, SuperAdmin; a SuperAdmin names the branch).
  Future<ExcelFile> exportMonth({
    required int year,
    required int month,
    int? centerId,
  }) => downloadExcel(
    _dio,
    '/Export/timesheet',
    body: {
      'filter': {'year': year, 'month': month, 'centerId': ?centerId},
    },
    fallbackName: 'timesheet_$year-${month.toString().padLeft(2, '0')}.xlsx',
  );

  /// `PUT /Timesheet/days`: marks (or clears) the days of one employee. 409: the month is checked
  /// or the person's salary of it is approved.
  Future<void> markDays(TimesheetMarkForm form) {
    return guardApi(() async {
      await _dio.put<JsonObject>('/Timesheet/days', data: form.toJson());
    });
  }

  /// `PUT /Timesheet/schedule/{id}`: a new version of the schedule, from `effectiveFrom` on.
  Future<void> setSchedule(int employeeUserId, TimesheetScheduleForm form) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Timesheet/schedule/$employeeUserId',
        data: form.toJson(),
      );
    });
  }

  /// `POST /Timesheet/holidays`: a day off for the whole branch.
  Future<void> addHoliday(DateTime date, String name, {int? centerId}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Timesheet/holidays',
        data: {
          'date': formatApiDate(date),
          'name': name.trim(),
          'centerId': ?centerId,
        },
      );
    });
  }

  /// `DELETE /Timesheet/holidays/{id}`.
  Future<void> deleteHoliday(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Timesheet/holidays/$id');
    });
  }

  /// `POST` or `DELETE /Timesheet/confirm`: marks the month as checked, or takes the mark off.
  Future<void> setConfirmed({
    required bool confirmed,
    required int year,
    required int month,
    int? centerId,
  }) {
    return guardApi(() async {
      final query = {'year': year, 'month': month, 'centerId': ?centerId};
      if (confirmed) {
        await _dio.post<JsonObject>(
          '/Timesheet/confirm',
          queryParameters: query,
        );
      } else {
        await _dio.delete<JsonObject>(
          '/Timesheet/confirm',
          queryParameters: query,
        );
      }
    });
  }
}
