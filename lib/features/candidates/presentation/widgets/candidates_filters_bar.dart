import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// The search by name above the applications and the status (new ones first, "All" clears it).
class CandidatesFiltersBar extends ConsumerWidget {
  const CandidatesFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchField(
            hint: l10n.studentsSearchHint,
            onChanged: ref.read(candidatesSearchProvider.notifier).set,
          ),
          const SizedBox(height: AppSpacing.s2),
          FilterOptionChip<CandidateStatus>(
            title: l10n.filterStatus,
            value: ref.watch(candidatesStatusFilterProvider),
            options: [
              for (final status in CandidateStatus.values)
                FilterOption(value: status, label: status.label(l10n)),
            ],
            onChanged: ref.read(candidatesStatusFilterProvider.notifier).set,
          ),
        ],
      ),
    );
  }
}
