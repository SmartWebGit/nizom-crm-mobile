import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';

/// A file the server made (an `.xlsx` export, a report in PDF): its bytes, its name and its type.
class ServerFile {
  const ServerFile({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;

  static const pdfMimeType = 'application/pdf';
}

/// Asks [path] for a file: `GET` with [query], or `POST` with [body] when there is one. The name
/// comes from `Content-Disposition` ([fallbackName] without it). An error comes as JSON with its
/// status, so it is an [ApiException] like any other; the file comes only with 200.
Future<({Uint8List bytes, String fileName})> requestServerFile(
  Dio dio,
  String path, {
  Object? body,
  Map<String, Object?>? query,
  required String fallbackName,
}) {
  return guardApi(() async {
    final response = await dio.request<List<int>>(
      path,
      data: body,
      queryParameters: query,
      options: Options(
        method: body == null ? 'GET' : 'POST',
        responseType: ResponseType.bytes,
      ),
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    return (
      bytes: Uint8List.fromList(bytes),
      fileName: fileNameFromDisposition(
        response.headers.value('content-disposition'),
        fallback: fallbackName,
      ),
    );
  });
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
