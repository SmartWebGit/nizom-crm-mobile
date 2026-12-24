import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/debt_write_off_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/write_off_details_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// A student's forgiven months on the staff's card, with the way to the whole journal. Takes no
/// place while loading and when there are none: most students have none.
class StudentDebtWriteOffsBlock extends ConsumerWidget {
  const StudentDebtWriteOffsBlock({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(studentDebtWriteOffsProvider(studentId));
    final error = value.error;
    final forbidden =
        error is ApiException && error.kind == ApiErrorKind.forbidden;
    // The heading stands over the rows and over a failure, and nowhere else.
    final hidden = value.hasError ? forbidden : value.value?.isEmpty ?? true;
    if (hidden) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.debtWriteOffsTitle),
        const SizedBox(height: AppSpacing.s2),
        AsyncBlock<List<DebtWriteOff>>(
          value: value,
          onRetry: () =>
              ref.invalidate(studentDebtWriteOffsProvider(studentId)),
          loading: const SizedBox.shrink(),
          data: (writeOffs) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, writeOff) in writeOffs.indexed) ...[
                if (index > 0) const SizedBox(height: AppSpacing.s1h),
                DebtWriteOffRow(
                  writeOff: writeOff,
                  showStudent: false,
                  onTap: () => WriteOffDetailsSheet.show(
                    context,
                    writeOff,
                    onOwnCard: true,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s3),
              AppButton(
                label: l10n.studentWriteOffsJournal,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.medium,
                onPressed: () => context.push(AppRoutes.debtWriteOffs),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
      ],
    );
  }
}
