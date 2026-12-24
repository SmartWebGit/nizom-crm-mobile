import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// A warning block of the staff home (see [DeskSection]): it loads without a skeleton, and [data]
/// draws nothing when all is well. A failed load is told with "Retry": silence would read as "all
/// is well" too. Forbidden to the role, it stays away.
class DeskAlertSection<T> extends StatelessWidget {
  const DeskAlertSection({
    super.key,
    required this.title,
    required this.value,
    required this.onRetry,
    required this.data,
  });

  /// Over the error; [data] brings its own title.
  final String title;
  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) data;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return data(value.requireValue);
    final error = value.error;
    if (error == null ||
        (error is ApiException && error.kind == ApiErrorKind.forbidden)) {
      return const SizedBox.shrink();
    }
    return DeskSection(
      title: title,
      child: value.isLoading
          ? const SkeletonTileList(avatar: false, itemCount: 1)
          : BlockErrorCard(
              message: errorMessage(context.l10n, error),
              onRetry: onRetry,
            ),
    );
  }
}
