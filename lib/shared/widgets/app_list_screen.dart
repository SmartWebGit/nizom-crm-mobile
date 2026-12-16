import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// The "list" screen template (DESIGN.md, "Шаблоны экранов"): a top bar with "back", the title
/// and a grey count under it, a "+" key when [onAdd] is given; under it the filters
/// ([AppFilterBar]) and the list that takes the rest of the screen. Give the list
/// [listPadding], so every list starts and ends at the same place.
class AppListScreen extends StatelessWidget {
  const AppListScreen({
    super.key,
    required this.title,
    required this.list,
    this.subtitle,
    this.filters,
    this.onAdd,
    this.addTooltip,
    this.actions = const [],
  }) : assert(
         onAdd == null || addTooltip != null,
         'The "+" key needs a tooltip',
       );

  final String title;

  /// Usually the count ("24 students"); `null` while loading.
  final String? subtitle;
  final Widget? filters;
  final Widget list;
  final VoidCallback? onAdd;
  final String? addTooltip;

  /// More keys of the top bar, before "+" (an export, a menu).
  final List<Widget> actions;

  /// Around the rows of the list.
  static const listPadding = EdgeInsets.fromLTRB(
    AppSpacing.screenH,
    AppSpacing.s3,
    AppSpacing.screenH,
    AppSpacing.s5,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keys = [
      ...actions,
      if (onAdd != null)
        AppIconButton(
          icon: LucideIcons.plus,
          tooltip: addTooltip!,
          onPressed: onAdd,
        ),
    ];
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          if (keys.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, key) in keys.indexed) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.s2),
                    key,
                  ],
                ],
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          ?filters,
          Expanded(child: list),
        ],
      ),
    );
  }
}
