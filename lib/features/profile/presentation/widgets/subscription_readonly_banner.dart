import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';

/// Notice at the top of profile and settings when the center's subscription is suspended
/// (`isReadOnlyProvider == true`): the shared [ReadOnlyBanner] of the kit.
class SubscriptionReadOnlyBanner extends StatelessWidget {
  const SubscriptionReadOnlyBanner({super.key});

  @override
  Widget build(BuildContext context) => const ReadOnlyBanner();
}
