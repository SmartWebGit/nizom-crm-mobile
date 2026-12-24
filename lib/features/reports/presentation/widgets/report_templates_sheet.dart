import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_template.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_template_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// What the person chose in [ReportTemplatesSheet]; the screen under it does the step, since a
/// sheet does not open over a sheet.
enum ReportTemplateAction { apply, create, edit, delete }

/// [template] is `null` only for [ReportTemplateAction.create].
typedef ReportTemplateStep = ({
  ReportTemplateAction action,
  ReportTemplate? template,
});

/// "Templates" of a report (web `ReportTemplates`): the saved sets of filters and columns, one's
/// own and the branch's shared ones. A tap opens the report with a template; the button under the
/// list saves what is on screen now.
class ReportTemplatesSheet extends ConsumerWidget {
  const ReportTemplatesSheet({
    super.key,
    required this.report,
    required this.current,
  });

  final ReportDef report;

  /// What the report on screen is asked for.
  final ReportQuery current;

  static Future<ReportTemplateStep?> show(
    BuildContext context, {
    required ReportDef report,
    required ReportQuery current,
  }) => showAppSheet<ReportTemplateStep>(
    context,
    builder: (_) => ReportTemplatesSheet(report: report, current: current),
  );

  void _leave(
    BuildContext context,
    ReportTemplateAction action, [
    ReportTemplate? template,
  ]) => Navigator.of(context).pop((action: action, template: template));

  Future<void> _menu(
    BuildContext context,
    BuildContext anchor,
    ReportTemplate template,
  ) async {
    final l10n = context.l10n;
    final action = await showAppMenu<ReportTemplateAction>(
      anchor,
      items: [
        AppMenuItem(
          value: ReportTemplateAction.edit,
          label: l10n.reportsTemplateEdit,
          icon: LucideIcons.pencil,
        ),
        AppMenuItem(
          value: ReportTemplateAction.delete,
          label: l10n.reportsTemplateDelete,
          icon: LucideIcons.trash2,
          danger: true,
        ),
      ],
    );
    if (action != null && context.mounted) _leave(context, action, template);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final readOnly = ref.watch(isReadOnlyProvider);
    return AppSheetFrame(
      title: l10n.reportsTemplates,
      subtitle: report.title,
      footer: AppButton(
        label: l10n.reportsTemplateNew,
        icon: LucideIcons.plus,
        locked: readOnly,
        onPressed: () => _leave(context, ReportTemplateAction.create),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppFormHint(l10n.reportsTemplatesHint),
          const SizedBox(height: AppSpacing.s3),
          AsyncBlock<List<ReportTemplate>>(
            value: ref.watch(reportTemplatesProvider(report.key)),
            onRetry: () => ref.invalidate(reportTemplatesProvider(report.key)),
            isEmpty: (templates) => templates.isEmpty,
            emptyMessage: l10n.reportsTemplatesEmpty,
            emptyIcon: LucideIcons.bookmark,
            loading: const SkeletonTileList(avatar: false),
            data: (templates) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final template in templates)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
                    child: ReportTemplateTile(
                      template: template,
                      selected:
                          template.queryFor(report.period.type) == current,
                      onTap: () =>
                          _leave(context, ReportTemplateAction.apply, template),
                      onMore: template.canEdit && !readOnly
                          ? (anchor) => _menu(context, anchor, template)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
