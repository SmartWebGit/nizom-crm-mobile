import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// Under [PagedListView]: "Retry" when the next page failed, a small spinner while it loads, else
/// nothing.
class PagedListFooter extends StatelessWidget {
  const PagedListFooter({super.key, required this.data, required this.onRetry});

  final PagedState<dynamic> data;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (data.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
        child: AppButton(
          label: context.l10n.retry,
          icon: LucideIcons.refreshCw,
          variant: AppButtonVariant.outline,
          expanded: false,
          onPressed: onRetry,
        ),
      );
    }
    if (data.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s4),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
