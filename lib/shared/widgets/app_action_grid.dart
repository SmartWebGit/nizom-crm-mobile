import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_action_key.dart';

/// Quick actions three in a row, two when the phone's text is set large, so a name is not cut. The
/// keys of one row are equally tall; an unfinished last row keeps the width of the keys above it.
class AppActionGrid extends StatelessWidget {
  const AppActionGrid({super.key, required this.children});

  final List<AppActionKey> children;

  static const int _columns = 3;
  static const int _columnsForLargeText = 2;

  /// From this text scale on the names need the wider keys.
  static const double _largeText = 1.25;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final columns = MediaQuery.textScalerOf(context).scale(1) >= _largeText
        ? _columnsForLargeText
        : _columns;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var start = 0; start < children.length; start += columns) ...[
          if (start > 0) const SizedBox(height: AppSpacing.s2),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = start; i < start + columns; i++) ...[
                  if (i > start) const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: i < children.length
                        ? children[i]
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
