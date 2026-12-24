import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/search/presentation/search_pages.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A screen found by its name; a tap opens it.
class SearchPageRow extends StatelessWidget {
  const SearchPageRow({super.key, required this.page});

  final SearchPage page;

  @override
  Widget build(BuildContext context) {
    final tone = context.appColors.soft(page.tone);
    return AppTile(
      leading: AppIconSquare(
        icon: page.icon,
        background: tone.background,
        foreground: tone.foreground,
        size: AppIconSquareSize.dense,
      ),
      title: page.label(context.l10n),
      onTap: () => page.inBar ? context.go(page.path) : context.push(page.path),
    );
  }
}
