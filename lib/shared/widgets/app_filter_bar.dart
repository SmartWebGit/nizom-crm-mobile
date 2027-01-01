import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// The filters above a list, the same on every screen (DESIGN.md, "Шаблоны экранов"):
/// a search field, then optional [fields] (a pair of dates), then one row of filter chips
/// ([FilterOptionChip] and the like) that scrolls sideways, starting with "Reset" while
/// [onReset] is given (pass it only when a chip is set). The search keeps its own "×".
class AppFilterBar extends StatelessWidget {
  const AppFilterBar({
    super.key,
    this.searchHint,
    this.onSearch,
    this.searchInitial = '',
    this.fields,
    this.chips = const [],
    this.onReset,
    this.inset = true,
  }) : assert(
         (searchHint == null) == (onSearch == null),
         'A search needs both a hint and a callback',
       );

  final String? searchHint;
  final ValueChanged<String>? onSearch;
  final String searchInitial;

  /// Fields between the search and the chips, such as a "from - to" pair of dates.
  final Widget? fields;
  final List<Widget> chips;

  /// Clears every chip; the "Reset" key shows only while this is not null.
  final VoidCallback? onReset;

  /// Off when the bar already sits inside the screen's padding (a block of a scrolling page).
  final bool inset;

  @override
  Widget build(BuildContext context) {
    final margin = EdgeInsets.symmetric(
      horizontal: inset ? AppSpacing.screenH : 0,
    );
    final rows = <Widget>[
      if (onSearch != null)
        Padding(
          padding: margin,
          child: SearchField(
            hint: searchHint!,
            initialValue: searchInitial,
            onChanged: onSearch!,
          ),
        ),
      if (fields != null) Padding(padding: margin, child: fields),
      if (chips.isNotEmpty || onReset != null) _chipRow(context, margin),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s2),
          row,
        ],
      ],
    );
  }

  /// The chips scroll edge to edge, so a long Tajik label or a sixth chip never wraps the list
  /// down the screen. "Reset" sits first when active so it stays reachable without scrolling past
  /// every chip.
  Widget _chipRow(BuildContext context, EdgeInsets margin) {
    final currentKey = ValueKey(onReset == null ? 'no-reset' : 'reset');
    final reset = AnimatedSize(
      duration: AppMotion.resolve(context, AppMotion.micro),
      curve: AppMotion.standard,
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedSwitcher(
        duration: AppMotion.resolve(context, AppMotion.micro),
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exitReverse,
        transitionBuilder: (child, animation) {
          final isCurrent = child.key == currentKey;
          return ExcludeSemantics(
            excluding: !isCurrent,
            child: IgnorePointer(
              ignoring: !isCurrent,
              child: FadeTransition(opacity: animation, child: child),
            ),
          );
        },
        child: onReset == null
            ? const SizedBox.shrink(key: ValueKey('no-reset'))
            : Padding(
                key: const ValueKey('reset'),
                padding: EdgeInsetsDirectional.only(
                  end: chips.isNotEmpty ? AppSpacing.s2 : 0,
                ),
                child: AppButton(
                  label: context.l10n.filterReset,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  expanded: false,
                  onPressed: onReset,
                ),
              ),
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: margin,
      child: Row(
        children: [
          reset,
          for (final (i, item) in chips.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.s2),
            item,
          ],
        ],
      ),
    );
  }
}
