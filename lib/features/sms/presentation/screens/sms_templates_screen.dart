import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/providers/center_card_provider.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/widgets/center_language_tile.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_template.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_templates_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_template_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "SMS templates": the automatic SMS of the branch with their switches and texts, in the
/// language picked on top (the branch's own at first).
class SmsTemplatesScreen extends ConsumerWidget {
  const SmsTemplatesScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(centerCardProvider)
      ..invalidate(smsTemplatesProvider);
    try {
      await ref.read(smsTemplatesProvider.future);
    } on Object {
      // The list shows its own error.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final templates = ref.watch(smsTemplatesProvider);
    final allBranches = ref.watch(smsTemplatesAllBranchesProvider);
    final language =
        ref.watch(smsTemplatesLanguageProvider) ?? templates.value?.language;
    const gap = SizedBox(height: AppSpacing.s3);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.smsTemplatesTitle),
      ),
      body: AppRefresh(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            const ReadOnlyBanner(),
            Text(
              l10n.smsTemplatesHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            gap,
            if (allBranches)
              SmsNote(
                icon: LucideIcons.building2,
                text: l10n.smsTemplatesAllBranches,
                tone: AppTone.info,
              )
            else ...[
              AppSegmented<String>(
                segments: [
                  for (final option in LanguageOption.all)
                    AppSegment(value: option.code, label: option.shortName),
                ],
                selected: language ?? LanguageOption.all.first.code,
                onChanged: ref.read(smsTemplatesLanguageProvider.notifier).set,
              ),
              const SizedBox(height: AppSpacing.s1h),
              Text(
                l10n.smsTemplatesLanguageHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              gap,
              CenterLanguageTile(
                // Without a picked language the texts are in the branch's own.
                onChanged: () => ref.invalidate(smsTemplatesProvider),
              ),
            ],
            gap,
            AsyncValueView<SmsTemplatesList>(
              value: templates,
              onRetry: () => ref.invalidate(smsTemplatesProvider),
              loading: const SkeletonTileList(),
              data: (data) {
                final rows = [
                  for (final info in data.events)
                    if (data.templates[info.event] case final template?)
                      SmsTemplateTile(
                        template: template,
                        placeholders: info.placeholders,
                      ),
                ];
                if (rows.isEmpty) {
                  return EmptyState(
                    message: l10n.smsTemplatesEmpty,
                    icon: LucideIcons.messageSquare,
                  );
                }
                return Column(
                  children: [
                    for (final row in rows) ...[
                      row,
                      const SizedBox(height: AppSpacing.s2),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
