import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A file the person chose: its bytes (already in memory) and its name with the extension.
class PickedFile {
  const PickedFile({required this.bytes, required this.name});

  final Uint8List bytes;
  final String name;
}

/// Why a chosen file was not taken: it is bigger than the limit, or the system gave no bytes.
class FilePickException implements Exception {
  const FilePickException({required this.maxMegabytes, required this.tooLarge});

  final int maxMegabytes;
  final bool tooLarge;
}

/// The system file chooser (documents and pictures from the phone's storage). One class between
/// the screens and the `file_picker` package, so a test can put its own in
/// [appFilePickerProvider].
class AppFilePicker {
  const AppFilePicker();

  /// What a teacher's document may be (`PUT /api/Mentor/document`).
  static const documentExtensions = [
    'pdf',
    'doc',
    'docx',
    'jpg',
    'jpeg',
    'png',
  ];
  static const documentMaxMegabytes = 50;

  /// What a file under a task may be (`POST /tasks/{id}/attachments`; the server's own limit is
  /// not in the docs, so the phone stops only the very big ones).
  static const taskExtensions = [
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'jpg',
    'jpeg',
    'png',
  ];
  static const taskMaxMegabytes = 20;

  /// What a picture may be (the course's `ImageFile`).
  static const imageExtensions = ['jpg', 'jpeg', 'png'];
  static const imageMaxMegabytes = 10;

  /// Opens the chooser. `null` when the person closes it without a file; a [FilePickException]
  /// when the file is too big or could not be read.
  Future<PickedFile?> pick({
    required List<String> extensions,
    required int maxMegabytes,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      withData: true,
    );
    final file = result?.files.singleOrNull;
    if (file == null) return null;
    final bytes = file.bytes;
    if (bytes == null) {
      throw FilePickException(maxMegabytes: maxMegabytes, tooLarge: false);
    }
    if (bytes.length > maxMegabytes * 1024 * 1024) {
      throw FilePickException(maxMegabytes: maxMegabytes, tooLarge: true);
    }
    return PickedFile(bytes: bytes, name: file.name);
  }
}

final appFilePickerProvider = Provider<AppFilePicker>(
  (ref) => const AppFilePicker(),
);
