import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/search_text.dart';
import 'package:nizom_crm_mobile/features/desk/domain/quick_action.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/quick_action_grid.dart';
import 'package:nizom_crm_mobile/features/search/presentation/providers/search_providers.dart';
import 'package:nizom_crm_mobile/features/search/presentation/search_pages.dart';
import 'package:nizom_crm_mobile/features/search/presentation/widgets/search_page_row.dart';
import 'package:nizom_crm_mobile/features/search/presentation/widgets/search_results.dart';
import 'package:nizom_crm_mobile/features/search/presentation/widgets/search_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// The staff's search over the whole app, the web's Ctrl+K palette: quick actions and screens by
/// their name, students, applications, groups, cluster groups and mentors by a name or a phone.
/// The keyboard is up at once; before anything is typed the quick actions are at hand.
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final text = ref.watch(searchQueryProvider);

    final actions = [
      if (role != null)
        for (final action in QuickAction.values)
          if (action.allowed(role) && matchesSearch(action.label(l10n), text))
            action,
    ];
    final pages = [
      if (role != null)
        for (final page in searchPages(role))
          if (text.isNotEmpty && matchesSearch(page.label(l10n), text)) page,
    ];

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        titleSpacing: AppSpacing.s2,
        title: Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.screenH),
          child: SearchField(
            hint: l10n.searchEverythingHint,
            autofocus: true,
            onChanged: ref.read(searchQueryProvider.notifier).set,
          ),
        ),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: context.screenPadding,
        children: [
          if (actions.isNotEmpty)
            SearchSection(
              label: l10n.searchQuickActions,
              child: QuickActionGrid(actions: actions),
            ),
          if (pages.isNotEmpty)
            SearchSection(
              label: l10n.searchPages,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, page) in pages.indexed) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.s1h),
                    SearchPageRow(page: page),
                  ],
                ],
              ),
            ),
          if (text.length >= minSearchLength)
            SearchResults(foundAbove: actions.isNotEmpty || pages.isNotEmpty)
          else
            AppFormHint(l10n.searchTypeMore),
        ],
      ),
    );
  }
}
