import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// What the server (or the phone) refused, on a soft red plate above the main button of a form
/// (a sheet, the login), or why the form cannot be sent at all. A live region: a screen reader reads
/// it out when it appears.
///
/// The plate itself is silent: it may be there from the start. The refusal is told by `SheetSubmit`
/// or `refusedFormFeedback()`, each time it happens.
class AppErrorPlate extends StatelessWidget {
  const AppErrorPlate({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final soft = context.appColors.soft(AppTone.error);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s3),
        decoration: BoxDecoration(
          color: soft.background,
          borderRadius: AppRadius.mdBorder,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.circleAlert, size: 18, color: soft.foreground),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: soft.foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
