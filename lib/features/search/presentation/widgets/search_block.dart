import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/search/presentation/widgets/search_section.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';

/// One kind of things the search found: the rows and, when the server has more of them, a hint to
/// type on. Found nothing, or still on the way for the first time: draws nothing (the screen has
/// one skeleton for all the kinds). The rows found before stay until the new ones come.
class SearchBlock<T> extends StatelessWidget {
  const SearchBlock({
    super.key,
    required this.label,
    required this.value,
    required this.onRetry,
    required this.row,
  });

  final String label;
  final AsyncValue<PaginatedResponse<T>> value;
  final VoidCallback onRetry;
  final Widget Function(T item) row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return value.when(
      skipLoadingOnReload: true,
      loading: () => const SizedBox.shrink(),
      error: (error, _) => SearchSection(
        label: label,
        child: BlockErrorCard(
          message: errorMessage(l10n, error),
          onRetry: onRetry,
        ),
      ),
      data: (page) => page.data.isEmpty
          ? const SizedBox.shrink()
          : SearchSection(
              label: label,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, item) in page.data.indexed) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.s1h),
                    row(item),
                  ],
                  if (page.totalRecords > page.data.length) ...[
                    const SizedBox(height: AppSpacing.s2),
                    AppFormHint(
                      l10n.searchMore(page.data.length, page.totalRecords),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
