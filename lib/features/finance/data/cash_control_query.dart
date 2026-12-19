import 'package:dio/dio.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';

/// The period (and the center) every request of the cash control carries.
Map<String, Object?> cashControlPeriod(
  DateTime from,
  DateTime to,
  int? centerId,
) => {
  'from': formatApiDate(from),
  'to': formatApiDate(to),
  'centerId': ?centerId,
};

/// `POST /Export/cash-control/<tab>`: every row of the tab with [filter], the server's columns.
Future<ExcelFile> exportCashControlTab(
  Dio dio,
  String tab,
  Map<String, Object?> filter,
) => downloadExcel(
  dio,
  '/Export/cash-control/$tab',
  body: {'filter': filter, 'columns': const <String>[]},
  fallbackName: 'cash-control-$tab.xlsx',
);
