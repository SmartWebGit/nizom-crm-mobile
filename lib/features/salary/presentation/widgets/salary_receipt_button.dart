import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:share_plus/share_plus.dart';

/// "Поделиться чеком" of a paid month: the link the person opens without signing in, handed to the
/// phone's share sheet. The server gives the whole address, the app does not build one.
class SalaryReceiptButton extends ConsumerStatefulWidget {
  const SalaryReceiptButton({super.key, required this.recordId});

  final int recordId;

  @override
  ConsumerState<SalaryReceiptButton> createState() =>
      _SalaryReceiptButtonState();
}

class _SalaryReceiptButtonState extends ConsumerState<SalaryReceiptButton> {
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    final l10n = context.l10n;
    // Read before the awaits: the toast still shows if the screen is left meanwhile.
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(salaryActionsProvider);
    setState(() => _busy = true);
    try {
      final link = Uri.tryParse(
        await actions.receiptUrl(widget.recordId) ?? '',
      );
      if (link == null || !link.hasAuthority) {
        messenger.showInfo(l10n.salaryReceiptNone);
        return;
      }
      await SharePlus.instance.share(ShareParams(uri: link));
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.salaryReceiptError),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppButton(
    label: context.l10n.walletShareReceipt,
    variant: AppButtonVariant.outline,
    icon: LucideIcons.share2,
    loading: _busy,
    onPressed: _share,
  );
}
