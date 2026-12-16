import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_pill.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';

/// The subjects of a new cluster: every subject of the catalog as a pill, several may be picked.
/// Nothing loaded (or no catalog): only the hint that subjects can be added on the card later.
class ClusterSubjectPills extends ConsumerWidget {
  const ClusterSubjectPills({
    super.key,
    required this.picked,
    required this.onToggle,
    this.enabled = true,
  });

  final Set<int> picked;
  final ValueChanged<int> onToggle;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subjects =
        ref.watch(subjectOptionsProvider).value ?? const <NamedItem>[];

    return AppLabeledField(
      label: l10n.clustersFormSubjects,
      enabled: enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (subjects.isNotEmpty) ...[
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                for (final subject in subjects)
                  AppChoicePill(
                    label: subject.name,
                    selected: picked.contains(subject.id),
                    onTap: enabled ? () => onToggle(subject.id) : null,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s1h),
          ],
          Text(
            l10n.clustersFormSubjectsHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
