import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The web's toolbar above the unmarked lessons: the period ("From" and "To"; empty is the 1st of
/// last month to yesterday), one group and one teacher, and "Reset" once anything is picked. A
/// lesson is never later than yesterday, so neither date goes past it.
class UnmarkedFiltersBar extends ConsumerWidget {
  const UnmarkedFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(unmarkedFilterProvider);
    final controller = ref.read(unmarkedFilterProvider.notifier);
    final today = dushanbeNow();
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final groups = ref.watch(groupOptionsProvider).value ?? const [];
    final mentors = ref.watch(mentorOptionsProvider).value ?? const [];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppDatePickerField(
                  label: l10n.unmarkedFrom,
                  hint: l10n.unmarkedFromHint,
                  value: filter.from,
                  maxDate: filter.to ?? yesterday,
                  onChanged: (day) => controller.set(filter.withFrom(day)),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: AppDatePickerField(
                  label: l10n.unmarkedTo,
                  hint: l10n.unmarkedToHint,
                  value: filter.to,
                  minDate: filter.from,
                  maxDate: yesterday,
                  onChanged: (day) => controller.set(filter.withTo(day)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              FilterOptionChip<int>(
                title: l10n.unmarkedAllGroups,
                value: filter.groupId,
                options: [
                  for (final group in groups)
                    FilterOption(value: group.id, label: group.name),
                ],
                onChanged: (id) => controller.set(filter.withGroup(id)),
              ),
              FilterOptionChip<int>(
                title: l10n.unmarkedAllMentors,
                value: filter.mentorId,
                options: [
                  for (final mentor in mentors)
                    FilterOption(value: mentor.id, label: mentor.fullName),
                ],
                onChanged: (id) => controller.set(filter.withMentor(id)),
              ),
              if (filter.isSet)
                AppButton(
                  label: l10n.unmarkedReset,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  expanded: false,
                  onPressed: controller.reset,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
