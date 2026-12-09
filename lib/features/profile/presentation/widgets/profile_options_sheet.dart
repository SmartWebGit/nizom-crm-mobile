import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One choice of [ProfileOptionsSheet].
class ProfileOption<T> {
  const ProfileOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.leading,
  });

  final T value;
  final String label;

  /// A word of explanation under an unclear label.
  final String? subtitle;

  /// A flag, an icon tile.
  final Widget? leading;
}

/// A choice of one in a profile sheet (language, theme, center): rows with an edge, the picked one
/// is "selected" with a check. A tap picks and closes the sheet.
class ProfileOptionsSheet<T> extends StatelessWidget {
  const ProfileOptionsSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selected,
    required this.onPicked,
  });

  final String title;

  /// What the choice changes.
  final String subtitle;
  final List<ProfileOption<T>> options;
  final T selected;
  final ValueChanged<T> onPicked;

  @override
  Widget build(BuildContext context) {
    return AppSheetFrame(
      title: title,
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, option) in options.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s1h),
            AppTile(
              title: option.label,
              subtitle: option.subtitle,
              titleMaxLines: 2,
              leading: option.leading,
              state: option.value == selected
                  ? TileState.selected
                  : TileState.normal,
              showChevron: false,
              trailing: option.value == selected
                  ? Icon(
                      LucideIcons.check,
                      size: 22,
                      color: context.appColors.primaryText,
                    )
                  : null,
              onTap: () {
                // `true`: a choice, not a dismissal, so the sheet's closing sound stays silent.
                Navigator.of(context).pop(true);
                onPicked(option.value);
              },
            ),
          ],
        ],
      ),
    );
  }
}
