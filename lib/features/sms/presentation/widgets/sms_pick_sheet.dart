import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_compose_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// Picks the groups, cohorts or students of a campaign, several at once; the picked stay picked
/// while the search changes. Returns them by id with their names, or `null` when closed.
class SmsPickSheet extends ConsumerStatefulWidget {
  const SmsPickSheet({super.key, required this.type, required this.picked});

  final SmsAudienceType type;
  final Map<int, String> picked;

  static Future<Map<int, String>?> show(
    BuildContext context,
    SmsAudienceType type,
    Map<int, String> picked,
  ) => showAppSheet<Map<int, String>>(
    context,
    builder: (_) => SmsPickSheet(type: type, picked: picked),
  );

  @override
  ConsumerState<SmsPickSheet> createState() => _SmsPickSheetState();
}

class _SmsPickSheetState extends ConsumerState<SmsPickSheet> {
  String _search = '';
  late final _picked = {...widget.picked};

  void _toggle(SmsPickOption option) => setState(() {
    if (_picked.remove(option.id) == null) _picked[option.id] = option.title;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final key = (widget.type, _search);
    final options = ref.watch(smsPickOptionsProvider(key));
    final students = widget.type == SmsAudienceType.students;
    return AppSheetFrame(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(
            title: switch (widget.type) {
              SmsAudienceType.clusterGroups => l10n.smsComposePickClusterGroups,
              SmsAudienceType.students => l10n.smsComposePickStudents,
              _ => l10n.smsComposePickGroups,
            },
            subtitle: _picked.isEmpty
                ? l10n.smsComposeNothingPicked
                : l10n.smsComposePicked(_picked.length),
          ),
          const SizedBox(height: AppSpacing.s2),
          SearchField(
            hint: students
                ? l10n.smsComposeSearchStudents
                : l10n.smsComposeSearchGroups,
            onChanged: (text) => setState(() => _search = text),
          ),
        ],
      ),
      footer: AppButton(
        label: l10n.done,
        onPressed: () => Navigator.of(context).pop(_picked),
      ),
      child: options.when(
        skipLoadingOnReload: true,
        loading: () => const Column(
          children: [
            SkeletonBox(height: 56),
            SizedBox(height: AppSpacing.s1h),
            SkeletonBox(height: 56),
          ],
        ),
        error: (e, _) => BlockErrorCard(
          message: errorMessage(l10n, e),
          onRetry: () => ref.invalidate(smsPickOptionsProvider(key)),
        ),
        data: (list) => list.isEmpty
            ? EmptyState(
                message: l10n.optionsNothingFound,
                icon: LucideIcons.searchX,
                framed: false,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, option) in list.indexed) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.s1h),
                    AppTile(
                      title: option.title,
                      subtitle:
                          option.subtitle == null || option.subtitle!.isEmpty
                          ? null
                          : option.subtitle,
                      trailing: _picked.containsKey(option.id)
                          ? const Icon(LucideIcons.check)
                          : null,
                      state: _picked.containsKey(option.id)
                          ? TileState.selected
                          : TileState.normal,
                      showChevron: false,
                      onTap: () => _toggle(option),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
