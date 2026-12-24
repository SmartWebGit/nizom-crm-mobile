import 'package:nizom_crm_mobile/core/network/server_file.dart';

/// An `.xlsx` file the server made (`nizom-docs/api/export.md`).
class ExcelFile extends ServerFile {
  const ExcelFile({required super.bytes, required super.fileName})
    : super(mimeType: excelMimeType);

  static const excelMimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
}
