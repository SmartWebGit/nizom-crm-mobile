import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/providers/audit_providers.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_record_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// One action in full: who, when, from where, and every record with its fields; the card of the
/// student, group or mentor it is about.
class AuditActionSheet extends ConsumerWidget {
  const AuditActionSheet({super.key, required this.action});

  final AuditAction action;

  static Future<void> show(BuildContext context, AuditAction action) =>
      showAppSheet<void>(
        context,
        builder: (_) => AuditActionSheet(action: action),
      );

  /// The card the action is about: the record's own, else its owner's.
  static String? cardPath(AuditRecord record) {
    final id = int.tryParse(record.entityId);
    final own = id != null && id > 0 ? _path(record.entityType, id) : null;
    if (own != null) return own;
    final ownerId = record.ownerId;
    final ownerType = record.ownerType;
    return ownerId == null || ownerId <= 0 || ownerType == null
        ? null
        : _path(ownerType, ownerId);
  }

  static String? _path(String type, int id) => switch (type) {
    'Student' => AppRoutes.studentCard(id),
    'Group' => '${AppRoutes.groups}/$id',
    'Mentor' => AppRoutes.mentorCard(id),
    'Employee' || 'User' => AppRoutes.employeeCard(id),
    'Course' => AppRoutes.courseCard(id),
    'Classroom' => AppRoutes.classroomCard(id),
    'ClusterGroup' => AppRoutes.clusterGroup(id),
    'PayrollRecord' => AppRoutes.salaryRecord(id),
    'TaskItem' || 'Task' || 'StaffTask' => AppRoutes.task(id),
    _ => null,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final full = action.recordsTruncated
        ? ref.watch(auditActionDetailProvider(action.id))
        : null;
    final records = full?.value?.records ?? action.records;
    final path = cardPath(action.primary);
    final userId = action.userId;
    final userName = action.userName;
    final narrowToUser =
        userId != null &&
        userName != null &&
        ref.watch(auditActionUserProvider) == null;
    const gap = SizedBox(height: AppSpacing.s2);
    return AppSheetFrame(
      title: l10n.auditTitle,
      footer: !narrowToUser && path == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s2,
              children: [
                if (narrowToUser)
                  AppButton(
                    label: l10n.auditOnlyThisUser,
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      ref
                          .read(auditActionUserProvider.notifier)
                          .set(userId, userName);
                      Navigator.of(context).pop();
                    },
                  ),
                if (path != null)
                  AppButton(
                    label: l10n.auditOpenCard,
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      router.push(path);
                    },
                  ),
              ],
            ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoItem(
            label: l10n.auditWho,
            value: action.userName ?? l10n.auditSystemName,
          ),
          gap,
          InfoItem(
            label: l10n.auditWhen,
            value: formatDateTime(action.occurredAt),
          ),
          if (action.centerName != null) ...[
            gap,
            InfoItem(label: l10n.auditBranch, value: action.centerName),
          ],
          if (action.ipAddress != null) ...[
            gap,
            InfoItem(label: l10n.auditIp, value: action.ipAddress),
          ],
          const SizedBox(height: AppSpacing.s3),
          SectionDivider(label: l10n.auditRecordsTitle),
          if (full != null && full.isLoading)
            const SkeletonBox(height: 120)
          else ...[
            if (full != null && full.hasError)
              BlockErrorCard(
                message: formErrorMessage(
                  l10n,
                  full.error!,
                  fallback: l10n.auditDetailError,
                ),
                onRetry: () =>
                    ref.invalidate(auditActionDetailProvider(action.id)),
              ),
            for (final record in records.isEmpty ? [action.primary] : records)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s2),
                child: AuditRecordView(record: record),
              ),
          ],
        ],
      ),
    );
  }
}
