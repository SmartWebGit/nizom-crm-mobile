import 'package:dio/dio.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';

/// The form-data of a cluster request: the text [fields] and, when one was picked, the [image]
/// under the key [imageKey] (without a file the server keeps the picture it has).
FormData formDataWithImage(
  List<MapEntry<String, String>> fields, {
  required String imageKey,
  PickedFile? image,
}) {
  return FormData()
    ..fields.addAll(fields)
    ..files.addAll([
      if (image != null)
        MapEntry(
          imageKey,
          MultipartFile.fromBytes(image.bytes, filename: image.name),
        ),
    ]);
}
