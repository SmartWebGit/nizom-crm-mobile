import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_wallet_tile.dart';

/// "Wallet" in the student's "Study" group: the same row as on the home (balance on the right,
/// what is due under it). Until the money loads, or when it fails, a plain row still opens the
/// wallet screen, which shows its own error with "Retry".
class ProfileStudentWalletRow extends ConsumerWidget {
  const ProfileStudentWalletRow({super.key, required this.studentId});

  /// `null` until `GET /User/me` answers.
  final int? studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = studentId;
    void open() => context.push(AppRoutes.studentWallet);
    final block = id == null
        ? null
        : ref.watch(studentWalletBlockProvider(id)).value;

    if (block == null) {
      return ProfileRow(
        icon: LucideIcons.wallet,
        title: context.l10n.studentWalletTitle,
        onTap: open,
      );
    }
    return StudentWalletTile(
      wallet: block.wallet,
      payment: block.payment,
      onTap: open,
    );
  }
}
