import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/subjects/domain/subject.dart';
import 'package:nizom_crm_mobile/features/subjects/presentation/providers/subjects_providers.dart';
import 'package:nizom_crm_mobile/features/subjects/presentation/widgets/subject_form_sheet.dart';
import 'package:nizom_crm_mobile/features/subjects/presentation/widgets/subject_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Subjects" of the branch (from "More" → "Study"): the list by name the clusters' menus are made
/// of; a row opens rename and delete, "+" adds one.
class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subjects = ref.watch(subjectsProvider);
    final count = subjects.value?.length;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.subjectsTitle),
            if (count != null && !subjects.isLoading)
              Text(
                l10n.subjectsCount(count),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          if (ref.watch(mayEditSubjectsProvider))
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: l10n.subjectsCreateTitle,
                onPressed: () => SubjectFormSheet.create(context),
              ),
            ),
        ],
      ),
      body: AsyncValueView<List<Subject>>(
        value: subjects,
        onRetry: () => ref.invalidate(subjectsProvider),
        loading: ListView(
          padding: context.screenPadding,
          children: const [SkeletonTileList(itemCount: 6, avatar: false)],
        ),
        data: (subjects) => AppRefresh(
          onRefresh: () => ref.refresh(subjectsProvider.future),
          child: subjects.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: context.screenPadding,
                  children: [
                    EmptyState(
                      message: l10n.subjectsEmpty,
                      icon: LucideIcons.bookOpen,
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: context.screenPadding,
                  itemCount: subjects.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.s1h),
                  itemBuilder: (_, index) =>
                      SubjectRow(subject: subjects[index]),
                ),
        ),
      ),
    );
  }
}
