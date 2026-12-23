import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';

/// Next to the marks of a lesson the mentor can no longer make "held" (`isHeldWindowClosed`): the
/// attendance is kept, but the lesson will not count until the staff mark it.
class JournalHeldWindowNote extends StatelessWidget {
  const JournalHeldWindowNote({super.key});

  @override
  Widget build(BuildContext context) => AppNotice(
    tone: AppTone.warning,
    icon: LucideIcons.triangleAlert,
    message: context.l10n.journalHeldWindowNote,
  );
}
