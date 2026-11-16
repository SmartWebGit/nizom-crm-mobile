import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/centers/data/centers_repository.dart';
import 'package:nizom_crm_mobile/features/centers/domain/center_option.dart';

/// List of centers for the SuperAdmin center switcher.
final centerOptionsProvider = FutureProvider<List<CenterOption>>(
  (ref) => ref.watch(centersRepositoryProvider).simple(),
);
