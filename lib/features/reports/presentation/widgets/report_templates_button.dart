import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_template.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_template_form_sheet.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_templates_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// "Templates" in the header of a report: opens the list and does what was chosen there — asks the
/// report anew ([onApply]), saves, edits or deletes a template.
class ReportTemplatesButton extends ConsumerWidget {
  const ReportTemplatesButton({
    super.key,
    required this.report,
    required this.link,
    required this.onApply,
  });

  final ReportDef report;
  final ReportLink link;
  final ValueChanged<ReportQuery> onApply;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final current = ref.read(reportQueryProvider(link));
    final step = await ReportTemplatesSheet.show(
      context,
      report: report,
      current: current,
    );
    if (step == null || !context.mounted) return;
    final template = step.template;
    switch (step.action) {
      case ReportTemplateAction.apply when template != null:
        onApply(template.queryFor(report.period.type));
      case ReportTemplateAction.delete when template != null:
        await _delete(context, ref, template);
      case _:
        await ReportTemplateFormSheet.show(
          context,
          report: report,
          current: current,
          template: template,
        );
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    ReportTemplate template,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(reportsActionsProvider);
    final sure = await showConfirmDialog(
      context,
      title: l10n.reportsTemplateDeleteAsk(template.name),
      confirmLabel: l10n.reportsTemplateDelete,
      danger: true,
    );
    if (!sure) return;
    try {
      await actions.deleteTemplate(report.key, template.id);
      messenger.showSuccess(
        l10n.reportsTemplateDeleted,
        event: ToastEvent.removed,
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(
          l10n,
          error,
          fallback: l10n.reportsTemplateDeleteFailed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppIconButton(
    icon: LucideIcons.bookmark,
    tooltip: context.l10n.reportsTemplates,
    onPressed: () => _open(context, ref),
  );
}
