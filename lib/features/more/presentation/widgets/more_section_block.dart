import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/more/domain/more_entry.dart';
import 'package:nizom_crm_mobile/features/more/presentation/widgets/more_entry_tile.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// One group of "More": its name and its lines, with live attention badges sourced from already
/// warm Home providers (so opening "More" never fires extra background requests).
class MoreSectionBlock extends ConsumerWidget {
  const MoreSectionBlock({
    super.key,
    required this.label,
    required this.entries,
    this.pinned = false,
  });

  final String label;
  final List<MoreEntry> entries;

  /// The group of the lines the person pinned.
  final bool pinned;

  int _countFor(WidgetRef ref, String path) {
    switch (path) {
      case AppRoutes.unmarkedLessons:
        return ref.watch(unmarkedCountProvider).value ?? 0;
      case AppRoutes.complaints:
        if (!ref.watch(deskCashAlertsProvider.exists)) return 0;
        return ref.watch(deskCashAlertsProvider).value?.openComplaints ?? 0;
      case AppRoutes.cashControl:
        if (!ref.watch(deskCashAlertsProvider.exists)) return 0;
        final s = ref.watch(deskCashAlertsProvider).value;
        if (s == null) return 0;
        return s.smsProblems +
            s.suspiciousPhones +
            s.chargeAnomalies +
            s.attendingNotPaying;
      case AppRoutes.debtors:
        if (!ref.watch(deskDebtsProvider.exists)) return 0;
        return ref.watch(deskDebtsProvider).value?.summary.uniqueDebtors ?? 0;
      case AppRoutes.candidates:
        if (!ref.watch(deskNewCandidatesProvider.exists)) return 0;
        return ref.watch(deskNewCandidatesProvider).value?.totalRecords ?? 0;
      case AppRoutes.reports:
        if (!ref.watch(attentionProvider.exists)) return 0;
        return ref.watch(attentionProvider).value?.length ?? 0;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(label: label),
        for (final entry in entries)
          Padding(
            key: ValueKey(entry.path),
            padding: const EdgeInsets.only(top: AppSpacing.s2),
            child: MoreEntryTile(
              entry: entry,
              pinned: pinned,
              count: _countFor(ref, entry.path),
            ),
          ),
      ],
    );
  }
}
