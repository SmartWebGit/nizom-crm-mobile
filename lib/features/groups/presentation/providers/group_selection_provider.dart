import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/shared/selection/id_selection.dart';

/// The students ticked in the group's "Students" tab, by group id; `null` while the tab is not in
/// selection mode.
final groupSelectionProvider = NotifierProvider.autoDispose
    .family<IdSelection, Set<int>?, int>(IdSelection.new);
