import 'dart:typed_data';

/// An `.xlsx` file the server made (`nizom-docs/api/export.md`): its bytes and its name.
class ExcelFile {
  const ExcelFile({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;

  static const mimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
}

/// The file name of a `Content-Disposition` header (`attachment; filename="a.xlsx";
/// filename*=UTF-8''a.xlsx`), the UTF-8 form first; [fallback] when there is none.
String fileNameFromDisposition(String? header, {required String fallback}) {
  if (header == null) return fallback;
  final encoded = RegExp(
    r"filename\*\s*=\s*UTF-8''([^;]+)",
    caseSensitive: false,
  ).firstMatch(header);
  if (encoded != null) {
    try {
      final name = Uri.decodeComponent(encoded.group(1)!.trim());
      if (name.isNotEmpty) return name;
    } on Object {
      // A broken escape: fall back to the plain name.
    }
  }
  final plain = RegExp(
    r'filename\s*=\s*"?([^";]+)"?',
    caseSensitive: false,
  ).firstMatch(header);
  final name = plain?.group(1)?.trim();
  return name == null || name.isEmpty ? fallback : name;
}
