import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_receipt_image.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_receipt_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// Another operation a line about money points to (what was cancelled, one charge of a month): a
/// tap unfolds its receipt under the row, a second one folds it. The receipt is asked for only
/// then; without a [code] the row does not open.
class MoneyReceiptTile extends StatefulWidget {
  const MoneyReceiptTile({
    super.key,
    required this.title,
    required this.code,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final String? code;

  @override
  State<MoneyReceiptTile> createState() => _MoneyReceiptTileState();
}

class _MoneyReceiptTileState extends State<MoneyReceiptTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final code = widget.code;
    final tone = context.appColors.soft(AppTone.neutral);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: code == null ? null : _open,
          child: AppTile(
            title: widget.title,
            titleMaxLines: 2,
            subtitle: widget.subtitle,
            subtitleMaxLines: 3,
            leading: AppIconSquare(
              icon: LucideIcons.receipt,
              background: tone.background,
              foreground: tone.foreground,
            ),
            trailing: code == null
                ? null
                : Icon(
                    _open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    size: 22,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            onTap: code == null ? null : () => setState(() => _open = !_open),
          ),
        ),
        AppReveal(
          child: code == null || !_open
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s2,
                    children: [
                      WalletReceiptImage(code: code),
                      WalletReceiptShareButton(code: code),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
