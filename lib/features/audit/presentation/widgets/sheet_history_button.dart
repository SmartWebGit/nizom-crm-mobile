import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/show_sheet_with_history.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Change history" at the bottom of a sheet opened by [showSheetWithHistory]. The sheet shows it
/// only to those who may read the history (`canViewAuditHistory`).
class SheetHistoryButton extends StatelessWidget {
  const SheetHistoryButton({super.key});

  @override
  Widget build(BuildContext context) => AppButton(
    label: context.l10n.auditTitle,
    icon: LucideIcons.history,
    variant: AppButtonVariant.text,
    size: AppButtonSize.medium,
    onPressed: () => Navigator.of(context).pop(SheetStep.history),
  );
}
