import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// "Manager's decision" for one student's transfer: don't charge for the lessons passed and / or
/// an own sum for the new group, both with a reason. Folded: the usual transfer does not need it.
class TransferDecisionBlock extends StatefulWidget {
  const TransferDecisionBlock({
    super.key,
    required this.waive,
    required this.onWaive,
    required this.amount,
    required this.onAmountChanged,
    required this.reason,
    required this.onReasonChanged,
    required this.maxAmount,
    required this.waivableAmount,
    required this.amountTooLarge,
    required this.reasonRequired,
    required this.reasonValid,
    this.enabled = true,
  });

  final bool waive;
  final ValueChanged<bool> onWaive;
  final TextEditingController amount;
  final VoidCallback onAmountChanged;
  final TextEditingController reason;
  final VoidCallback onReasonChanged;

  /// The most that may be typed; `null` until the preview said it.
  final num? maxAmount;
  final num waivableAmount;
  final bool amountTooLarge;
  final bool reasonRequired;
  final bool reasonValid;
  final bool enabled;

  static const reasonMaxLength = 500;

  @override
  State<TransferDecisionBlock> createState() => _TransferDecisionBlockState();
}

class _TransferDecisionBlockState extends State<TransferDecisionBlock> {
  bool _open = false;

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final max = widget.maxAmount;
    const gap = SizedBox(height: AppSpacing.s3);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s2),
        Text(l10n.transferDecisionHint, style: muted),
        gap,
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.transferWaive, style: theme.textTheme.bodyMedium),
                  if (widget.waivableAmount > 0)
                    Text(
                      l10n.transferWaiveHint(formatTjs(widget.waivableAmount)),
                      style: muted,
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            AppSwitch(
              value: widget.waive,
              onChanged: widget.enabled ? widget.onWaive : null,
            ),
          ],
        ),
        gap,
        AppTextField(
          controller: widget.amount,
          label: l10n.transferOwnAmount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: const [AmountInputFormatter()],
          enabled: widget.enabled && max != 0,
          hasError: widget.amountTooLarge,
          onChanged: (_) => widget.onAmountChanged(),
        ),
        if (max != null) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(
            widget.amountTooLarge
                ? l10n.transferOwnAmountTooLarge(formatTjs(max))
                : l10n.transferOwnAmountHint(formatTjs(max)),
            style: widget.amountTooLarge
                ? muted?.copyWith(color: theme.colorScheme.error)
                : muted,
          ),
        ],
        if (widget.reasonRequired) ...[
          gap,
          AppTextField(
            controller: widget.reason,
            label: l10n.transferReason,
            hint: l10n.transferReasonHint,
            enabled: widget.enabled,
            minLines: 2,
            maxLines: 4,
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                TransferDecisionBlock.reasonMaxLength,
              ),
            ],
            onChanged: (_) => widget.onReasonChanged(),
          ),
          if (!widget.reasonValid) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(l10n.transferReasonError, style: muted),
          ],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTile(
          title: context.l10n.transferDecisionTitle,
          trailing: Icon(
            _open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
          ),
          showChevron: false,
          onTap: () => setState(() => _open = !_open),
        ),
        // Folded, but "Move" waits for the reason: say so.
        if (!_open && widget.reasonRequired && !widget.reasonValid)
          Text(
            '${context.l10n.transferReason}: '
            '${context.l10n.transferReasonError}',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        AppReveal(child: _open ? _body(context) : null),
      ],
    );
  }
}
