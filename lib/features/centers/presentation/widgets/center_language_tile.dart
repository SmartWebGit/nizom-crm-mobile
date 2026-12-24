import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/centers/domain/center_card.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/providers/center_card_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/language_options_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// "Branch language": what SMS, letters and receipts are written in. A tap picks another one,
/// saved at once; the app's own language stays.
class CenterLanguageTile extends ConsumerStatefulWidget {
  const CenterLanguageTile({super.key, this.onChanged});

  /// The branch speaks another language now: what the screen shows in it reloads.
  final VoidCallback? onChanged;

  @override
  ConsumerState<CenterLanguageTile> createState() => _CenterLanguageTileState();
}

class _CenterLanguageTileState extends ConsumerState<CenterLanguageTile> {
  /// The picked language while it is being saved: the tile shows it at once.
  String? _saving;

  Future<void> _pick(CenterCard center) async {
    if (_saving != null) return;
    final l10n = context.l10n;
    if (ref.read(isReadOnlyProvider)) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    await showAppSheet<bool>(
      context,
      builder: (_) => LanguageOptionsSheet(
        title: l10n.centerLanguageTitle,
        subtitle: l10n.centerLanguageHint,
        selected: center.language ?? '',
        onPicked: (code) {
          if (code != center.language) _save(center.id, code);
        },
      ),
    );
  }

  Future<void> _save(int centerId, String code) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = code);
    try {
      await ref.read(centerActionsProvider).setLanguage(centerId, code);
      messenger.showSuccess(l10n.centerLanguageSaved);
      if (!mounted) return;
      widget.onChanged?.call();
      // Until the card is read again it still holds the old language.
      await ref.read(centerCardProvider.future);
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.centerLanguageError),
      );
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AsyncBlock<CenterCard?>(
      value: ref.watch(centerCardProvider),
      onRetry: () => ref.invalidate(centerCardProvider),
      loading: const SkeletonTileList(itemCount: 1),
      isEmpty: (center) => center == null,
      isSecondary: true,
      data: (center) {
        final language = LanguageOption.byCode(
          _saving ?? center?.language ?? '',
        );
        return AppTile(
          title: context.l10n.centerLanguageTitle,
          subtitle: language.nativeName,
          leading: LanguageFlag(asset: language.flagAsset),
          onTap: () => _pick(center!),
        );
      },
    );
  }
}
