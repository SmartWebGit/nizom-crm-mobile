import 'package:nizom_crm_mobile/core/network/server_file.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a file the server made to the system "Share" sheet, from where it is opened or saved (as
/// the payslip).
Future<void> shareServerFile(ServerFile file) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(file.bytes, mimeType: file.mimeType)],
      fileNameOverrides: [file.fileName],
    ),
  );
}
