import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/files/file_pick_message.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// Uploads on their way, by the address they go to: a second tap does nothing until the server
/// answers.
final _uploading = <String>{};

/// Picks a file from the phone (pdf, Word, Excel or a picture, up to 50 MB) and gives it to [send]
/// at once; the person's old document is replaced. [owner] names whose it is ("student/7"). While
/// the branch's subscription is paused it only says so.
Future<void> uploadPersonDocument(
  BuildContext context,
  WidgetRef ref, {
  required String owner,
  required Future<void> Function(Uint8List bytes, String fileName) send,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  if (ref.read(isReadOnlyProvider)) {
    messenger.showWarning(l10n.subscriptionReadOnlyBanner);
    return;
  }
  if (!_uploading.add(owner)) return;
  final picker = ref.read(appFilePickerProvider);
  try {
    final file = await picker.pick(
      extensions: AppFilePicker.documentExtensions,
      maxMegabytes: AppFilePicker.documentMaxMegabytes,
    );
    if (file == null) return;
    messenger.showInfo(l10n.mentorDocumentUploading);
    await send(file.bytes, file.name);
    messenger.showSuccess(l10n.mentorDocumentSaved);
  } on FilePickException catch (error) {
    messenger.showWarning(filePickMessage(l10n, error));
  } on Object catch (error) {
    messenger.showError(
      formReasonMessage(l10n, error, fallback: l10n.mentorDocumentError),
    );
  } finally {
    _uploading.remove(owner);
  }
}
