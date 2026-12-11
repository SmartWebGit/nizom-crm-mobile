import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_row.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_sheet.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "New applications" on the front desk's home: the newest ones nobody has handled, to ring, and
/// "All applications" for the list.
class DeskCandidatesBlock extends StatelessWidget {
  const DeskCandidatesBlock({super.key, required this.page});

  final PaginatedResponse<Candidate> page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, candidate) in page.data.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.s1h),
          CandidateRow(
            candidate: candidate,
            onTap: () => CandidateSheet.show(context, candidate),
          ),
        ],
        const SizedBox(height: AppSpacing.s2),
        AppButton(
          label: l10n.deskAllCandidates(page.totalRecords),
          variant: AppButtonVariant.outline,
          size: AppButtonSize.medium,
          onPressed: () => context.push(AppRoutes.candidates),
        ),
      ],
    );
  }
}
