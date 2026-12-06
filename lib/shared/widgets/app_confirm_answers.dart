import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// Two equal buttons side by side; one under the other, the action first, when the longer label
/// would be cut in half of the row.
class AppConfirmAnswers extends StatelessWidget {
  const AppConfirmAnswers({
    super.key,
    required this.cancel,
    required this.confirm,
    required this.longest,
  });

  final Widget cancel;
  final Widget confirm;
  final String longest;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: longest,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final room =
            (constraints.maxWidth - AppSpacing.s2) / 2 -
            AppButtonSize.medium.horizontalPadding * 2;
        final fits = painter.width <= room;
        painter.dispose();
        if (fits) {
          return Row(
            children: [
              Expanded(child: cancel),
              const SizedBox(width: AppSpacing.s2),
              Expanded(child: confirm),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            confirm,
            const SizedBox(height: AppSpacing.s2),
            cancel,
          ],
        );
      },
    );
  }
}
