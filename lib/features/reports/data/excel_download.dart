import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';

/// `POST [path]` with [body], answered by an `.xlsx` file (`nizom-docs/api/export.md`): the bytes and
/// the name from `Content-Disposition` ([fallbackName] without it). An error comes as JSON with its
/// status, so it is an [ApiException] like any other; the file comes only with 200.
Future<ExcelFile> downloadExcel(
  Dio dio,
  String path, {
  required Object body,
  required String fallbackName,
}) {
  return guardApi(() async {
    final response = await dio.post<List<int>>(
      path,
      data: body,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    return ExcelFile(
      bytes: Uint8List.fromList(bytes),
      fileName: fileNameFromDisposition(
        response.headers.value('content-disposition'),
        fallback: fallbackName,
      ),
    );
  });
}
