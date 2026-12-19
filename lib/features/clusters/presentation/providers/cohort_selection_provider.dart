import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/shared/selection/id_selection.dart';

/// The students ticked in the cluster group's list, by cohort id; `null` while the list is not in
/// selection mode.
final cohortSelectionProvider = NotifierProvider.autoDispose
    .family<IdSelection, Set<int>?, int>(IdSelection.new);
