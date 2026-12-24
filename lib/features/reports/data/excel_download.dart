import 'package:dio/dio.dart';
import 'package:nizom_crm_mobile/core/network/server_file.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';

/// `POST [path]` with [body], answered by an `.xlsx` file (`nizom-docs/api/export.md`);
/// [fallbackName] is its name when the answer has none.
Future<ExcelFile> downloadExcel(
  Dio dio,
  String path, {
  required Object body,
  required String fallbackName,
}) async {
  final file = await requestServerFile(
    dio,
    path,
    body: body,
    fallbackName: fallbackName,
  );
  return ExcelFile(bytes: file.bytes, fileName: file.fileName);
}
