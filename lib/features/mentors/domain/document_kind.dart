import 'dart:typed_data';

/// What a downloaded file is, by its first bytes: the server names it by the stored extension but
/// answers the bytes only.
({String mime, String extension}) documentKind(Uint8List bytes) {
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
    return (
      mime: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      extension: 'docx',
    );
  }
  if (starts(const [0xD0, 0xCF, 0x11, 0xE0])) {
    return (mime: 'application/msword', extension: 'doc');
  }
  return (mime: 'application/octet-stream', extension: 'bin');
}
