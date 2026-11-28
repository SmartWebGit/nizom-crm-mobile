import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/change_email_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_snack_bar.dart';

/// Opens the "change email" sheet; after a change reloads the profile and says so.
Future<void> openChangeEmail(
  BuildContext context,
  WidgetRef ref,
  String? currentEmail,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final successMessage = context.l10n.changeEmailSuccess;
  final changed = await ChangeEmailSheet.show(
    context,
    initialEmail: currentEmail,
  );
  if (changed) {
    ref.invalidate(userProfileProvider);
    messenger.showSuccess(successMessage);
  }
}
