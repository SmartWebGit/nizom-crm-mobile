import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_template.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_templates_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_template_sheet.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_template_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One automatic SMS: its name, the text that goes out and the switch. A tap opens the text (not
/// in "all branches": there only the switches work).
class SmsTemplateTile extends ConsumerWidget {
  const SmsTemplateTile({
    super.key,
    required this.template,
    required this.placeholders,
  });

  final SmsTemplate template;
  final List<String> placeholders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final allBranches = ref.watch(smsTemplatesAllBranchesProvider);
    final on = template.enabledCentersCount;
    final total = template.centersCount;
    final badges = [
      if (!allBranches && !template.isUsingDefault)
        StatusBadge(label: l10n.smsTemplateCustom, tone: AppTone.info),
      if (allBranches && on != null && total != null)
        StatusBadge(
          label: l10n.smsTemplatesEnabledIn(on, total),
          tone: template.isPartlyEnabled ? AppTone.warning : AppTone.neutral,
        ),
    ];
    return AppTile(
      title: template.event.label(l10n),
      subtitle: template.body,
      subtitleMaxLines: 3,
      showChevron: false,
      trailing: SmsTemplateSwitch(template: template),
      bottom: badges.isEmpty
          ? null
          : Wrap(
              spacing: AppSpacing.s1h,
              runSpacing: AppSpacing.s1h,
              children: badges,
            ),
      onTap: allBranches
          ? null
          : () => SmsTemplateSheet.show(context, template, placeholders),
    );
  }
}
