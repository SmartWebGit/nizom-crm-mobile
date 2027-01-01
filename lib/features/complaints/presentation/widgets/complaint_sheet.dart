import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/receipt_complaint.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/widgets/complaint_resolve_sheet.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/widgets/complaint_row.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_facts_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// A complaint whole: the client's words and phone (a button rings them), the operation it is
/// about and, once closed, who closed it and what they wrote. An open one has "Close the
/// complaint": a note of what was found, then it moves to the closed ones.
class ComplaintSheet extends ConsumerWidget {
  const ComplaintSheet({super.key, required this.complaint});

  final ReceiptComplaint complaint;

  static Future<void> show(BuildContext context, ReceiptComplaint complaint) =>
      showAppSheet<void>(
        context,
        builder: (_) => ComplaintSheet(complaint: complaint),
      );

  Future<void> _resolve(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final saved = context.l10n.complaintsResolved;
    final done = await ComplaintResolveSheet.show(context, complaint.id);
    if (done != true) return;
    navigator.pop();
    messenger.showSuccess(saved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final item = complaint;
    final amount = item.amount;
    final phone = item.contactPhone;
    final role = ref.watch(currentRoleProvider);
    final linkPath = switch (item) {
      ReceiptComplaint(:final studentId?) when studentId > 0 =>
        AppRoutes.studentCard(studentId),
      ReceiptComplaint(:final payrollRecordId?) when payrollRecordId > 0 =>
        AppRoutes.salaryRecord(payrollRecordId),
      _ => null,
    };
    final canOpenLink =
        linkPath != null && role != null && canAccessPath(role, linkPath);
    return AppSheetFrame(
      title: l10n.complaintsTitle,
      footer: item.resolved
          ? null
          : AppButton(
              label: l10n.complaintsResolve,
              locked: ref.watch(isReadOnlyProvider),
              onPressed: () => _resolve(context),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (item.text.isNotEmpty)
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.s3),
              child: Text(item.text, style: theme.textTheme.bodyLarge),
            ),
          if (phone != null) ...[
            if (item.text.isNotEmpty) const SizedBox(height: AppSpacing.s2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatPhone(phone),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                PhoneCallButton(phone: phone),
              ],
            ),
          ],
          if (canOpenLink) ...[
            if (item.text.isNotEmpty || phone != null)
              const SizedBox(height: AppSpacing.s3),
            AppTile(
              title:
                  item.personName ??
                  (item.isPayout
                      ? l10n.complaintsPayout
                      : l10n.cashOpenStudent),
              subtitle: item.personName == null
                  ? null
                  : (item.isPayout
                        ? l10n.complaintsPayout
                        : l10n.cashOpenStudent),
              leading: Icon(
                item.isPayout ? LucideIcons.banknote : LucideIcons.user,
              ),
              onTap: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.push(linkPath);
              },
            ),
          ],
          const SizedBox(height: AppSpacing.s4),
          SectionDivider(label: l10n.complaintsSectionOperation),
          const SizedBox(height: AppSpacing.s2),
          PersonFactsCard(
            facts: [
              (
                icon: LucideIcons.user,
                label: item.isPayout
                    ? l10n.complaintsPaidTo
                    : l10n.complaintsStudent,
                value: item.personName,
              ),
              (
                icon: LucideIcons.receipt,
                label: l10n.complaintsOperation,
                value: [
                  complaintOperationLabel(l10n, item),
                  if (amount != null) formatTjs(amount),
                ].join(' · '),
              ),
              (
                icon: LucideIcons.calendarClock,
                label: l10n.complaintsOperationDate,
                value: item.operationDate == null
                    ? null
                    : formatDateTime(item.operationDate),
              ),
              (
                icon: LucideIcons.userCheck,
                label: l10n.complaintsCashier,
                value: item.cashierName,
              ),
              if (item.centerName != null)
                (
                  icon: LucideIcons.building2,
                  label: l10n.fieldCenter,
                  value: item.centerName,
                ),
            ],
          ),
          if (item.resolved) ...[
            const SizedBox(height: AppSpacing.s4),
            SectionDivider(label: l10n.complaintsSectionResolution),
            const SizedBox(height: AppSpacing.s2),
            PersonFactsCard(
              facts: [
                (
                  icon: LucideIcons.userCheck,
                  label: l10n.complaintsResolvedBy,
                  value: [
                    ?item.resolvedByName,
                    if (item.resolvedAt != null)
                      formatDateTime(item.resolvedAt),
                  ].join(' · '),
                ),
                (
                  icon: LucideIcons.messageSquareText,
                  label: l10n.complaintsResolutionNote,
                  value: item.resolutionNote,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
