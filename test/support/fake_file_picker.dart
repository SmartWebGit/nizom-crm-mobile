import 'dart:typed_data';

import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';

/// A chooser that answers at once with [file], nothing (the person closed it) or [error].
class FakeFilePicker extends AppFilePicker {
  FakeFilePicker({this.file, this.error});

  final PickedFile? file;
  final FilePickException? error;

  /// What the screen asked for, one entry per opened chooser.
  final asked = <List<String>>[];

  @override
  Future<PickedFile?> pick({
    required List<String> extensions,
    required int maxMegabytes,
  }) async {
    asked.add(extensions);
    final failure = error;
    if (failure != null) throw failure;
    return file;
  }

  static PickedFile pdf([String name = 'contract.pdf']) =>
      PickedFile(bytes: Uint8List.fromList([1, 2, 3]), name: name);
}
