import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentors_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The search and the gender chip above the teachers, as the web's filters.
class MentorsFiltersBar extends ConsumerWidget {
  const MentorsFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppFilterBar(
      searchHint: l10n.mentorsSearchHint,
      onSearch: ref.read(mentorsSearchProvider.notifier).set,
      chips: [
        FilterOptionChip<Gender>(
          title: l10n.filterGender,
          value: ref.watch(mentorsGenderProvider),
          options: [
            for (final value in Gender.values)
              FilterOption(value: value, label: value.label(l10n)),
          ],
          onChanged: ref.read(mentorsGenderProvider.notifier).set,
        ),
      ],
    );
  }
}
