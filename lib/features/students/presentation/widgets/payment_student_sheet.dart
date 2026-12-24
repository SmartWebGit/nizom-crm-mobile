import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/search_text.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/payment_student_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// The first step of "Accept a payment" from the home (the web's payment picker): whose money it
/// is, by name or phone. The keyboard is up at once; a tap returns the student.
class PaymentStudentSheet extends ConsumerStatefulWidget {
  const PaymentStudentSheet({super.key});

  static Future<StudentListItem?> show(BuildContext context) =>
      showAppSheet<StudentListItem>(
        context,
        builder: (_) => const PaymentStudentSheet(),
      );

  @override
  ConsumerState<PaymentStudentSheet> createState() =>
      _PaymentStudentSheetState();
}

class _PaymentStudentSheetState extends ConsumerState<PaymentStudentSheet> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSheetFrame(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(title: l10n.topUpTitle, subtitle: l10n.paymentPickWho),
          const SizedBox(height: AppSpacing.s2),
          SearchField(
            hint: l10n.smsComposeSearchStudents,
            autofocus: true,
            onChanged: (text) => setState(() => _search = text),
          ),
        ],
      ),
      child: _search.length < minSearchLength
          ? EmptyState(
              message: l10n.paymentPickHint,
              icon: LucideIcons.search,
              framed: false,
            )
          : ref
                .watch(studentPickProvider(_search))
                .when(
                  skipLoadingOnReload: true,
                  loading: () => const SkeletonTileList(),
                  error: (error, _) => BlockErrorCard(
                    message: errorMessage(l10n, error),
                    onRetry: () => ref.invalidate(studentPickProvider(_search)),
                  ),
                  data: (page) => page.data.isEmpty
                      ? EmptyState(
                          message: l10n.paymentPickNobody,
                          icon: LucideIcons.searchX,
                          framed: false,
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (index, student)
                                in page.data.indexed) ...[
                              if (index > 0)
                                const SizedBox(height: AppSpacing.s1h),
                              PaymentStudentRow(
                                student: student,
                                onTap: () => Navigator.of(context).pop(student),
                              ),
                            ],
                            // The money must not go to a namesake: say there are more of them.
                            if (page.totalRecords > page.data.length) ...[
                              const SizedBox(height: AppSpacing.s2),
                              AppFormHint(
                                l10n.searchMore(
                                  page.data.length,
                                  page.totalRecords,
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
    );
  }
}
