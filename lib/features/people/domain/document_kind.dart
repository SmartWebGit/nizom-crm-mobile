import 'dart:typed_data';

const _word =
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
const _sheet =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

const _byExtension = <String, String>{
  'pdf': 'application/pdf',
  'doc': 'application/msword',
  'docx': _word,
  'xls': 'application/vnd.ms-excel',
  'xlsx': _sheet,
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
};

/// The extension of a stored file ("/uploads/documents/52.PDF" gives "pdf"), `null` without a known
/// one.
String? documentExtension(String? path) {
  if (path == null) return null;
  final dot = path.lastIndexOf('.');
  if (dot < 0) return null;
  final extension = path.substring(dot + 1).toLowerCase();
  return _byExtension.containsKey(extension) ? extension : null;
}

/// What a downloaded file is: by the extension the server stores it with ([path]), else by its
/// first bytes. The bytes alone cannot tell a spreadsheet from a Word file: both are a zip.
({String mime, String extension}) documentKind(
  Uint8List bytes, {
  String? path,
}) {
  final known = documentExtension(path);
  if (known != null) return (mime: _byExtension[known]!, extension: known);
  bool starts(List<int> head) =>
      bytes.length >= head.length &&
      [for (var i = 0; i < head.length; i++) bytes[i] == head[i]]
          .every((e) => e);
  if (starts(const [0x25, 0x50, 0x44, 0x46])) {
    return (mime: 'application/pdf', extension: 'pdf');
  }
  if (starts(const [0x89, 0x50, 0x4E, 0x47])) {
    return (mime: 'image/png', extension: 'png');
  }
  if (starts(const [0xFF, 0xD8, 0xFF])) {
    return (mime: 'image/jpeg', extension: 'jpg');
  }
  if (starts(const [0x50, 0x4B, 0x03, 0x04])) {
    return (mime: _word, extension: 'docx');
  }
  if (starts(const [0xD0, 0xCF, 0x11, 0xE0])) {
    return (mime: 'application/msword', extension: 'doc');
  }
  return (mime: 'application/octet-stream', extension: 'bin');
}
