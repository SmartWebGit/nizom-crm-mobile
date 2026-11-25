import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// The teacher of a lesson, picked from all teachers. `value: null` shows the hint: the group's main
/// teacher. Shared by the lesson settings and the form of an extra lesson. Staff only: the caller
/// decides whether to show it at all.
class JournalMentorPicker extends ConsumerWidget {
  const JournalMentorPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mentors = ref.watch(mentorOptionsProvider);

    return mentors.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s2),
        child: LinearProgressIndicator(),
      ),
      error: (error, _) => Text(
        errorMessage(l10n, error),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.error,
        ),
      ),
      data: (list) => AppSelect<int>(
        label: l10n.journalLessonMentorLabel,
        hint: l10n.journalMainMentorHint,
        labelAbove: true,
        value: value,
        options: [
          for (final mentor in list)
            AppSelectOption<int>(value: mentor.id, label: mentor.fullName),
        ],
        onChanged: (id) {
          if (id != null) onChanged(id);
        },
      ),
    );
  }
}
