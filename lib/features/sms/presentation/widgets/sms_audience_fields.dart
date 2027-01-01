import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_pick_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// Whom the campaign goes to: the kind of audience, the picked groups, cohorts or students (or
/// typed numbers), and for students — to them, their parents or both, only those who study now.
class SmsAudienceFields extends StatelessWidget {
  const SmsAudienceFields({
    super.key,
    required this.draft,
    required this.names,
    required this.phones,
    required this.onChanged,
    this.enabled = true,
  });

  final SmsCampaignDraft draft;

  /// The names of the picked ids, for the picker's row.
  final Map<int, String> names;
  final TextEditingController phones;
  final void Function(SmsCampaignDraft draft, Map<int, String> names) onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final picked = await SmsPickSheet.show(context, draft.type, names);
    if (picked == null) return;
    onChanged(draft.copyWith(ids: picked.keys.toSet()), picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = draft.type;
    const gap = SizedBox(height: AppSpacing.s3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelect<SmsAudienceType>(
          label: l10n.smsComposeType,
          labelAbove: true,
          enabled: enabled,
          value: type,
          options: [
            for (final value in SmsAudienceType.values)
              AppSelectOption(value: value, label: value.label(l10n)),
          ],
          onChanged: (value) {
            if (value == null || value == type) return;
            onChanged(draft.copyWith(type: value, ids: const {}), const {});
          },
        ),
        if (type.takesIds) ...[
          gap,
          AppTile(
            title: names.isEmpty
                ? switch (type) {
                    SmsAudienceType.clusterGroups =>
                      l10n.smsComposePickClusterGroups,
                    SmsAudienceType.students => l10n.smsComposePickStudents,
                    _ => l10n.smsComposePickGroups,
                  }
                : l10n.smsComposePicked(names.length),
            subtitle: names.isEmpty ? null : names.values.join(', '),
            leading: const Icon(LucideIcons.listChecks),
            onTap: enabled ? () => _pick(context) : null,
          ),
        ],
        if (type == SmsAudienceType.phoneNumbers) ...[
          gap,
          AppTextField(
            controller: phones,
            label: l10n.smsComposePhones,
            hint: l10n.smsComposePhonesHint,
            enabled: enabled,
            keyboardType: TextInputType.multiline,
            minLines: 3,
            maxLines: 8,
            onChanged: (text) =>
                onChanged(draft.copyWith(phoneNumbers: text), names),
          ),
        ],
        if (type.hasStudents) ...[
          gap,
          AppChoiceChips<SmsAudienceRecipients>(
            label: l10n.smsComposeSendTo,
            enabled: enabled,
            options: [
              for (final value in SmsAudienceRecipients.values)
                AppSelectOption(value: value, label: value.label(l10n)),
            ],
            value: draft.recipients,
            onChanged: (value) =>
                onChanged(draft.copyWith(recipients: value), names),
          ),
        ],
        if (type != SmsAudienceType.phoneNumbers &&
            type != SmsAudienceType.employees) ...[
          const SizedBox(height: AppSpacing.s2),
          Row(
            children: [
              Expanded(child: Text(l10n.smsComposeOnlyActive)),
              AppSwitch(
                value: draft.onlyActive,
                onChanged: enabled
                    ? (value) =>
                          onChanged(draft.copyWith(onlyActive: value), names)
                    : null,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
