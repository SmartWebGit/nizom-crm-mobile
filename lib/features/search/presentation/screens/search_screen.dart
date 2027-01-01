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
/// their name, students, applications, groups, cluster groups, mentors and employees by a name or
/// phone. Local matches filter immediately; server lists follow the debounced query (or submit).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _localQuery = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final serverQuery = ref.watch(searchQueryProvider);
    final local = _localQuery;

    final actions = [
      if (role != null)
        for (final action in QuickAction.values)
          if (action.allowed(role) && matchesSearch(action.label(l10n), local))
            action,
    ];
    final pages = [
      if (role != null)
        for (final page in searchPages(role))
          if (local.isNotEmpty && matchesSearch(page.label(l10n), local)) page,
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
            onImmediateChanged: (value) => setState(() => _localQuery = value),
            onChanged: ref.read(searchQueryProvider.notifier).set,
            onSubmitted: (_) => FocusScope.of(context).unfocus(),
          ),
        ),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: context.screenPadding,
        children: [
          if (serverQuery.length < minSearchLength) ...[
            AppFormHint(l10n.searchTypeMore),
            const SizedBox(height: AppSpacing.s2),
          ],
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
          if (serverQuery.length >= minSearchLength)
            SearchResults(foundAbove: actions.isNotEmpty || pages.isNotEmpty),
        ],
      ),
    );
  }
}
