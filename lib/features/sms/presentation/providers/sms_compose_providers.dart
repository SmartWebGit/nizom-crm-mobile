import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/search_text.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cluster_groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';
import 'package:nizom_crm_mobile/features/sms/data/sms_repository.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_preview.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';

/// One row of the "pick groups / cohorts / students" sheet.
class SmsPickOption {
  const SmsPickOption({required this.id, required this.title, this.subtitle});

  final int id;
  final String title;
  final String? subtitle;
}

/// What the pick sheet lists for an audience [type] and a search.
final smsPickOptionsProvider = FutureProvider.autoDispose
    .family<List<SmsPickOption>, (SmsAudienceType, String)>((ref, key) async {
      final (type, search) = key;
      final query = search.trim();
      switch (type) {
        case SmsAudienceType.groups:
          final groups = await ref.watch(groupOptionsProvider.future);
          return [
            for (final group in groups)
              if (matchesSearch(group.name, query))
                SmsPickOption(id: group.id, title: group.name),
          ];
        case SmsAudienceType.clusterGroups:
          final page = await ref
              .watch(clusterGroupsRepositoryProvider)
              .getPage(
                pageNumber: 1,
                pageSize: 50,
                name: query.isEmpty ? null : query,
                status: GroupStatus.active,
                centerId: ref.watch(centerIdFilterProvider),
              );
          return [
            for (final group in page.data)
              SmsPickOption(
                id: group.id,
                title: group.name,
                subtitle: group.clusterName,
              ),
          ];
        case SmsAudienceType.students:
          final page = await ref.watch(
            studentPickProvider(search.trim()).future,
          );
          return [
            for (final student in page.data)
              SmsPickOption(
                id: student.id,
                title: student.fullName,
                subtitle: student.groups.map((group) => group.name).join(', '),
              ),
          ];
        case _:
          return const [];
      }
    });

final smsComposeActionsProvider = Provider<SmsComposeActions>(
  SmsComposeActions.new,
);

/// The preview and the sending of a new campaign; the branch is the SuperAdmin's picked one.
class SmsComposeActions {
  SmsComposeActions(this._ref);

  final Ref _ref;

  int? get _centerId => _ref.read(centerIdFilterProvider);

  Future<SmsCampaignPreview> preview(SmsCampaignDraft draft) =>
      _ref.read(smsRepositoryProvider).preview(draft, centerId: _centerId);

  Future<SmsCampaign> send(
    SmsCampaignDraft draft,
    String idempotencyKey,
  ) async {
    final campaign = await _ref
        .read(smsRepositoryProvider)
        .createCampaign(
          draft,
          idempotencyKey: idempotencyKey,
          centerId: _centerId,
        );
    _ref.read(smsActionsProvider).campaignCreated();
    return campaign;
  }
}
