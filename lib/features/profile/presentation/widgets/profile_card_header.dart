import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// The title row of a profile card, with "Show all" when the card shows only part of a list.
class ProfileCardHeader extends StatelessWidget {
  const ProfileCardHeader({super.key, required this.title, this.onShowAll});

  final String title;

  /// `null`: everything is already in the card, no button.
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) {
    final onShowAll = this.onShowAll;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onShowAll != null) ...[
          const SizedBox(width: AppSpacing.s2),
          TextButton(
            onPressed: onShowAll,
            style: TextButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              minimumSize: const Size(0, AppSizes.buttonSmall),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
            ),
            child: Text(context.l10n.showAll, maxLines: 1, softWrap: false),
          ),
        ],
      ],
    );
  }
}
