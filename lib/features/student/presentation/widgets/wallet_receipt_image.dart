import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// The cash desk's receipt of one operation, as printed (`OnlineReceipt/{code}/image`). While it
/// loads, a receipt-shaped skeleton; a failure stays inside the sheet with "Retry".
class WalletReceiptImage extends ConsumerWidget {
  const WalletReceiptImage({super.key, required this.code});

  final String code;

  /// About the height of a printed receipt on a phone.
  static const double _skeletonHeight = 320;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return ref
        .watch(walletReceiptImageProvider(code))
        .when(
          loading: () => const SkeletonBox(height: _skeletonHeight),
          error: (error, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                error is ApiException && error.kind == ApiErrorKind.notFound
                    ? l10n.walletReceiptMissing
                    : errorMessage(l10n, error),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              AppButton(
                label: l10n.retry,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.medium,
                onPressed: () =>
                    ref.invalidate(walletReceiptImageProvider(code)),
              ),
            ],
          ),
          data: (bytes) => ClipRRect(
            borderRadius: AppRadius.mdBorder,
            child: Image.memory(
              bytes,
              fit: BoxFit.fitWidth,
              semanticLabel: l10n.studentOnlineReceipt,
            ),
          ),
        );
  }
}
