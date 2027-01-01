import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_preview.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_compose_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_audience_fields.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_compose_text.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_issue_notes.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_preview_card.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_schedule_fields.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';

/// "New campaign": whom, the text with labels, now or later. Every change asks the server for a
/// preview (who gets it, the cost, what stops it); sending asks once more with the numbers. One
/// idempotency key per opened form, so a retry never sends twice.
class SmsCampaignNewScreen extends ConsumerStatefulWidget {
  const SmsCampaignNewScreen({
    super.key,
    this.initial,
    this.initialNames = const {},
  });

  /// "Repeat" of an earlier campaign, or "Write SMS" from a student's card.
  final SmsCampaignDraft? initial;

  /// The names of [initial]'s picked ids, for the picker's row.
  final Map<int, String> initialNames;

  @override
  ConsumerState<SmsCampaignNewScreen> createState() =>
      _SmsCampaignNewScreenState();
}

class _SmsCampaignNewScreenState extends ConsumerState<SmsCampaignNewScreen> {
  late SmsCampaignDraft _draft = widget.initial ?? const SmsCampaignDraft();
  late Map<int, String> _names = widget.initialNames;
  late final _text = TextEditingController(text: _draft.text);
  late final _phones = TextEditingController(text: _draft.phoneNumbers);

  /// One key per campaign the user means: a retry of the same draft reuses it, any change to the
  /// draft makes a new one (the server would answer a reused key with the first campaign).
  String _idempotencyKey = createIdempotencyKey();

  SmsCampaignPreview? _preview;
  bool _previewFailed = false;
  bool _previewFresh = false;
  int _previewGeneration = 0;
  Timer? _debounce;
  bool _sending = false;
  bool _done = false;

  static const _previewDelay = Duration(
    milliseconds: 500,
  ); // design-ok: debounce, not an animation

  @override
  void initState() {
    super.initState();
    if (ref.read(effectiveCenterIdProvider) != null) {
      _askPreview();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    _phones.dispose();
    super.dispose();
  }

  /// Nothing the person would lose by leaving: no text, no numbers, and no picks beyond the ones
  /// the form was opened with.
  bool get _isEmpty =>
      _text.text.trim().isEmpty &&
      (_draft.ids.isEmpty ||
          setEquals(_draft.ids, widget.initial?.ids ?? const <int>{})) &&
      _phones.text.trim().isEmpty;

  void _change(SmsCampaignDraft draft, [Map<int, String>? names]) {
    setState(() {
      _idempotencyKey = createIdempotencyKey();
      _draft = draft;
      if (names != null) _names = names;
      _previewFresh = false;
    });
    _debounce?.cancel();
    _debounce = Timer(_previewDelay, _askPreview);
  }

  Future<void> _askPreview() async {
    final generation = ++_previewGeneration;
    final draft = _draft;
    try {
      final preview = await ref.read(smsComposeActionsProvider).preview(draft);
      if (!mounted || generation != _previewGeneration) return;
      setState(() {
        _preview = preview;
        _previewFailed = false;
        _previewFresh = true;
      });
    } on Object {
      if (!mounted || generation != _previewGeneration) return;
      setState(() {
        _preview = null;
        _previewFailed = true;
      });
    }
  }

  Future<void> _send() async {
    final preview = _preview;
    if (_sending || preview == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final at = _draft.scheduledAt;
    final sure = await showConfirmDialog(
      context,
      title: at == null
          ? l10n.smsComposeConfirmTitle
          : l10n.smsComposeConfirmScheduleTitle,
      message: at == null
          ? l10n.smsComposeConfirmMessage(
              preview.recipients,
              preview.totalParts,
            )
          : l10n.smsComposeConfirmScheduleMessage(
              formatDateTime(at),
              preview.recipients,
              preview.totalParts,
            ),
      confirmLabel: at == null ? l10n.smsComposeSend : l10n.smsComposeSchedule,
      tone: AppTone.warning,
    );
    if (!sure || !mounted) return;
    setState(() => _sending = true);
    try {
      await ref.read(smsComposeActionsProvider).send(_draft, _idempotencyKey);
      messenger.showSuccess(
        at == null ? l10n.smsComposeSent : l10n.smsComposeScheduled,
      );
      _done = true;
      if (mounted) navigator.pop();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.smsComposeError),
      );
      if (mounted) setState(() => _sending = false);
      unawaited(_askPreview());
    }
  }

  Future<void> _confirmLeave() async {
    if (_sending) return;
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final leave = await showConfirmDialog(
      context,
      title: l10n.smsComposeLeaveTitle,
      confirmLabel: l10n.smsComposeLeave,
      tone: AppTone.warning,
    );
    if (!leave || !mounted) return;
    _done = true;
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasBranch = ref.watch(effectiveCenterIdProvider) != null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = hasBranch && !_sending && !isReadOnly;
    final preview = _preview;
    final canSend =
        hasBranch &&
        !isReadOnly &&
        _previewFresh &&
        preview != null &&
        preview.canSend &&
        !_sending;
    const gap = SizedBox(height: AppSpacing.s4);
    return PopScope(
      canPop: _done || (_isEmpty && !_sending),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          leadingWidth: AppBackButton.width,
          title: Text(l10n.smsNewCampaign),
        ),
        body: ListView(
          padding: context.screenPadding,
          children: [
            const ReadOnlyBanner(),
            if (!hasBranch) ...[
              SmsNote(
                icon: LucideIcons.building2,
                tone: AppTone.info,
                text: l10n.smsPickBranch,
              ),
              gap,
            ],
            SmsAudienceFields(
              draft: _draft,
              names: _names,
              phones: _phones,
              enabled: enabled,
              onChanged: _change,
            ),
            SmsIssueNotes(preview: preview, fields: const {'audience'}),
            gap,
            SmsComposeText(
              controller: _text,
              placeholders: preview?.placeholders ?? const [],
              enabled: enabled,
              onChanged: (text) => _change(_draft.copyWith(text: text)),
            ),
            SmsIssueNotes(preview: preview, fields: const {'text'}),
            gap,
            SmsScheduleFields(
              value: _draft.scheduledAt,
              enabled: enabled,
              onChanged: (at) =>
                  _change(_draft.copyWith(scheduledAt: () => at)),
            ),
            SmsIssueNotes(preview: preview, fields: const {'schedule'}),
            gap,
            SmsPreviewCard(
              preview: preview,
              failed: _previewFailed,
              onSendAt: enabled
                  ? (at) => _change(_draft.copyWith(scheduledAt: () => at))
                  : null,
            ),
            gap,
            AppButton(
              label: _draft.scheduledAt == null
                  ? l10n.smsComposeSend
                  : l10n.smsComposeSchedule,
              icon: LucideIcons.send,
              loading: _sending,
              locked: isReadOnly,
              onPressed: canSend ? _send : null,
            ),
          ],
        ),
      ),
    );
  }
}
