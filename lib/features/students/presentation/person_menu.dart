import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_top_up_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_menu.dart';

enum _PersonStep { acceptPayment, message }

/// What the staff do with a student right from a list, by a long press on the row: take their
/// money, write to them from the branch, or reach them from the phone itself ([withCall] when the
/// row has no phone button). Only what the role may do is listed; while the subscription is paused,
/// only the phone's own ways are left.
Future<void> showPersonMenu(
  BuildContext context,
  WidgetRef ref, {
  required int studentId,
  required String name,
  String? phone,
  bool withCall = false,
}) async {
  final l10n = context.l10n;
  final role = ref.read(currentRoleProvider);
  final readOnly = ref.read(isReadOnlyProvider);
  final number = phone?.trim() ?? '';
  final items = <AppMenuItem<Object>>[
    if (!readOnly && can(role, AppAction.financeTransactionsCreate))
      AppMenuItem(
        value: _PersonStep.acceptPayment,
        label: l10n.topUpTitle,
        icon: LucideIcons.wallet,
      ),
    // Without a picked branch the campaign form has nowhere to send from.
    if (!readOnly &&
        can(role, AppAction.settingsSmsLogsView) &&
        ref.read(effectiveCenterIdProvider) != null)
      AppMenuItem(
        value: _PersonStep.message,
        label: l10n.studentWriteSms,
        icon: LucideIcons.messageSquareText,
      ),
    if (number.isNotEmpty) ...phoneMenuItems(l10n, withCall: withCall),
  ];
  if (items.isEmpty) return;

  final step = await showAppMenu<Object>(context, items: items);
  if (step == null || !context.mounted) return;
  switch (step) {
    case _PersonStep.acceptPayment:
      await StudentTopUpSheet.show(
        context,
        studentId: studentId,
        studentName: name,
      );
    case _PersonStep.message:
      await context.push(
        AppRoutes.smsNew,
        extra: smsToStudent(id: studentId, name: name),
      );
    case final PhoneAction action:
      await runPhoneAction(context, ref, action, number);
  }
}
