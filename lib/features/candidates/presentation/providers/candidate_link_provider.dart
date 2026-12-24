import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/config/env.dart';

/// The web's address, behind a provider so tests can give one.
final webUrlProvider = Provider<String>((_) => Env.webUrl);

/// The public application form of the branch on the web: the staff send it to whoever wants to
/// study, and what they fill in comes to "Applications". `null` when the build does not know the
/// web's address ([Env.webUrl]) or no branch is picked.
final candidateFormLinkProvider = Provider<Uri?>((ref) {
  final web = ref.watch(webUrlProvider);
  final centerId = ref.watch(effectiveCenterIdProvider);
  if (web.isEmpty || centerId == null) return null;
  return Uri.tryParse('$web/create/candidate/$centerId');
});
