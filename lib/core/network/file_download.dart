import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';

/// `GET [path]` answered by a file: its bytes. An empty answer is an error, there is nothing to
/// open; an error answer comes as JSON with its status, so it is an [ApiException] like any other.
///
/// [path] is a route of the API or the full address of a stored file (`Env.fileUrl`). The access
/// token goes only to our own server: an address on another host (a file store) is asked without
/// it.
Future<Uint8List> downloadBytes(Dio dio, String path) {
  return guardApi(() async {
    final host = Uri.parse(path).host;
    final ours = host.isEmpty || host == Uri.parse(dio.options.baseUrl).host;
    final response = await (ours ? dio : _otherHost(dio)).get<List<int>>(
      path,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    return Uint8List.fromList(bytes);
  });
}

/// A bare client for another host, as patient as [dio] (without limits a dead address would keep
/// the button spinning).
Dio _otherHost(Dio dio) => Dio(
  BaseOptions(
    connectTimeout: dio.options.connectTimeout,
    receiveTimeout: dio.options.receiveTimeout,
  ),
);
