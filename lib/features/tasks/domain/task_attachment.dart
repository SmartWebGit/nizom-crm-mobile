import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A file under a task (`TaskAttachmentDto`). [url] is the full address for the download.
class TaskAttachment {
  const TaskAttachment({
    required this.id,
    required this.name,
    this.url,
    this.contentType,
    this.sizeBytes,
    this.uploaderId,
    this.uploaderName,
    this.createdAt,
  });

  factory TaskAttachment.fromJson(Map<String, dynamic> json) => TaskAttachment(
    id: looseInt(json['id']) ?? 0,
    name:
        nonEmptyString(json['originalFileName']) ??
        nonEmptyString(json['fileName']) ??
        'file',
    url: fileUrl(json['filePath']),
    contentType: nonEmptyString(json['contentType']),
    sizeBytes: looseInt(json['sizeBytes']),
    uploaderId: looseInt(json['uploadedByUserId']),
    uploaderName: nonEmptyString(json['uploadedByFullName']),
    createdAt: parseDate(json['createdAt']),
  );

  final int id;
  final String name;
  final String? url;

  /// What the server says the file is (`application/pdf`); `null` when it does not.
  final String? contentType;
  final int? sizeBytes;
  final int? uploaderId;
  final String? uploaderName;
  final DateTime? createdAt;
}
