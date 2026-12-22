import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/student_sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_row.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// The latest SMS about a student (to them and their parents), a row opening the SMS, and "All
/// SMS" once there may be more.
class StudentSmsBlock extends ConsumerWidget {
  const StudentSmsBlock({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncBlock<List<SmsLog>>(
      value: ref.watch(studentRecentSmsProvider(studentId)),
      onRetry: () => ref.invalidate(studentRecentSmsProvider(studentId)),
      isEmpty: (logs) => logs.isEmpty,
      emptyMessage: l10n.studentSmsEmpty,
      emptyIcon: LucideIcons.messageSquare,
      loading: const SkeletonTileList(),
      data: (logs) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, log) in logs.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s1h),
            SmsLogRow(
              log: log,
              onTap: () => SmsLogSheet.show(context, log, studentLink: false),
            ),
          ],
          if (logs.length >= studentSmsRecentShown) ...[
            const SizedBox(height: AppSpacing.s3),
            AppButton(
              label: l10n.studentSmsAll,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: () => context.push(AppRoutes.studentSms(studentId)),
            ),
          ],
        ],
      ),
    );
  }
}
