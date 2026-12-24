import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// The magnifier that opens the search over the whole app: next to the bell on the staff's home and
/// at the title of "More".
class SearchButton extends StatelessWidget {
  const SearchButton({super.key});

  @override
  Widget build(BuildContext context) => AppIconButton(
    icon: LucideIcons.search,
    tooltip: context.l10n.searchTitle,
    size: 44,
    onPressed: () => context.push(AppRoutes.search),
  );
}
