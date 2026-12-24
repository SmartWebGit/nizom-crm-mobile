import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/search_text.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// The sheet of every picker ([AppSelect], `FilterOptionChip`): the same rows with an edge as the
/// language and theme sheets of the profile, the picked one "selected" with a check. The
/// [clearLabel] row ("All", "No classroom") comes first. A long list ([searchFrom] options or
/// more: courses, mentors) gets a search box on top. Closes with a [SheetChoice].
class AppSelectSheet<T> extends StatefulWidget {
  const AppSelectSheet({
    super.key,
    required this.title,
    required this.options,
    required this.value,
    required this.clearLabel,
  });

  /// From this many options on, the sheet can be searched.
  static const searchFrom = 8;

  final String title;
  final List<AppSelectOption<T>> options;
  final T? value;
  final String? clearLabel;

  @override
  State<AppSelectSheet<T>> createState() => _AppSelectSheetState<T>();
}

class _AppSelectSheetState<T> extends State<AppSelectSheet<T>> {
  String _query = '';

  void _pick(T? value) {
    AppSounds.play(AppSound.tap);
    // A choice, not a dismissal: the sheet's closing sound stays silent.
    Navigator.of(context).pop(SheetChoice<T>(value));
  }

  Widget _row(String label, T? value, {String? caption}) {
    final selected = value == widget.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
      child: AppTile(
        title: label,
        titleMaxLines: 2,
        subtitle: caption,
        state: selected ? TileState.selected : TileState.normal,
        showChevron: false,
        trailing: selected
            ? Icon(
                LucideIcons.check,
                size: 22,
                color: context.appColors.primaryText,
              )
            : null,
        onTap: () => _pick(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final searchable = widget.options.length >= AppSelectSheet.searchFrom;
    final shown = [
      for (final option in widget.options)
        if (matchesSearch(option.label, _query)) option,
    ];
    final clearLabel = widget.clearLabel;

    // The search sits in the header, out of the scroll: it stays in reach down a long list.
    return AppSheetFrame(
      title: searchable ? null : widget.title,
      header: searchable
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSheetHeader(title: widget.title),
                const SizedBox(height: AppSpacing.s2),
                SearchField(
                  hint: l10n.optionsSearchHint,
                  debounce: Duration.zero,
                  onChanged: (text) => setState(() => _query = text),
                ),
              ],
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (clearLabel != null && _query.trim().isEmpty)
            _row(clearLabel, null),
          for (final option in shown)
            _row(option.label, option.value, caption: option.caption),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
              child: Text(
                l10n.optionsNothingFound,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
