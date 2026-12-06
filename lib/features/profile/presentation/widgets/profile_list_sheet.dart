import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// "Show all" of a profile card: a sheet that can be pulled up, a title and the whole list with
/// dividers. The sizes are the sheet's share of the screen.
Future<void> showProfileListSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required Widget Function(BuildContext context, T item) itemBuilder,
  double initialChildSize = 0.6,
  double minChildSize = 0.35,
  double maxChildSize = 0.85,
}) {
  final theme = Theme.of(context);
  return showAppSheet<void>(
    context,
    builder: (sheetContext) => SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: initialChildSize,
        minChildSize: minChildSize,
        maxChildSize: maxChildSize,
        builder: (_, controller) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                0,
                AppSpacing.screenH,
                AppSpacing.s3,
              ),
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            Expanded(
              child: ListView.separated(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  0,
                  AppSpacing.screenH,
                  AppSpacing.s4,
                ),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: AppSpacing.s4),
                itemBuilder: (_, index) =>
                    itemBuilder(sheetContext, items[index]),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
