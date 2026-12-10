import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:share_plus/share_plus.dart';

/// "Share the receipt": sends the receipt picture through the phone's share sheet (to a parent, to
/// a chat). Shown once the picture has loaded; a second tap while sharing does nothing.
class WalletReceiptShareButton extends ConsumerStatefulWidget {
  const WalletReceiptShareButton({super.key, required this.code});

  final String code;

  @override
  ConsumerState<WalletReceiptShareButton> createState() =>
      _WalletReceiptShareButtonState();
}

class _WalletReceiptShareButtonState
    extends ConsumerState<WalletReceiptShareButton> {
  bool _sharing = false;

  Future<void> _share() async {
    final bytes = ref.read(walletReceiptImageProvider(widget.code)).value;
    if (bytes == null || _sharing) return;
    final l10n = context.l10n;
    // Read before the await: the toast still shows if the sheet is closed meanwhile.
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'image/png')],
          fileNameOverrides: ['receipt-${widget.code}.png'],
        ),
      );
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(walletReceiptImageProvider(widget.code)).hasValue;
    if (!loaded) return const SizedBox.shrink();
    return AppButton(
      label: context.l10n.walletShareReceipt,
      icon: LucideIcons.share2,
      loading: _sharing,
      onPressed: _share,
    );
  }
}
