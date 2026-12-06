import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/change_email_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// Opens the "change email" sheet and says so after a change (the profile reloads by itself:
/// `ProfileAccountActions.changeEmail`).
Future<void> openChangeEmail(BuildContext context, String? currentEmail) async {
  final messenger = ScaffoldMessenger.of(context);
  final successMessage = context.l10n.changeEmailSuccess;
  final changed = await ChangeEmailSheet.show(
    context,
    initialEmail: currentEmail,
  );
  if (changed) messenger.showSuccess(successMessage);
}
