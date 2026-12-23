import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// What the launch of a cluster group did, in the server's words: the subgroups that began, how
/// many students were charged and who was not. Too long for a toast, and the names matter.
class CohortActivatedSheet extends StatelessWidget {
  const CohortActivatedSheet({
    super.key,
    required this.name,
    required this.account,
  });

  final String name;
  final String account;

  static Future<void> show(
    BuildContext context, {
    required String name,
    required String account,
  }) => showAppSheet<void>(
    context,
    builder: (_) => CohortActivatedSheet(name: name, account: account),
  );

  @override
  Widget build(BuildContext context) => AppSheetFrame(
    title: context.l10n.clustersCohortActivated,
    subtitle: name,
    footer: AppButton(
      label: context.l10n.done,
      onPressed: () => Navigator.of(context).pop(),
    ),
    child: Text(account, style: Theme.of(context).textTheme.bodyMedium),
  );
}
