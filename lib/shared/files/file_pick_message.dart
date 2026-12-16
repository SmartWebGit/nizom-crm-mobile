import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';

/// The text for a file the chooser did not take.
String filePickMessage(AppLocalizations l10n, FilePickException error) =>
    error.tooLarge
    ? l10n.filePickTooLarge(error.maxMegabytes)
    : l10n.filePickFailed;
