import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:share_plus/share_plus.dart';

enum _LinkStep { share, copy }

/// "Application form link" above the applications: the branch's public form at [link], to send to
/// somebody or to copy for a post.
class CandidateLinkButton extends StatelessWidget {
  const CandidateLinkButton({super.key, required this.link});

  final Uri link;

  Future<void> _open(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final step = await showAppMenu(
      context,
      items: [
        AppMenuItem(
          value: _LinkStep.share,
          label: l10n.candidateFormLinkShare,
          icon: LucideIcons.share2,
        ),
        AppMenuItem(
          value: _LinkStep.copy,
          label: l10n.candidateFormLinkCopy,
          icon: LucideIcons.copy,
        ),
      ],
    );
    switch (step) {
      case _LinkStep.share:
        await SharePlus.instance.share(ShareParams(uri: link));
      case _LinkStep.copy:
        await Clipboard.setData(ClipboardData(text: '$link'));
        messenger.showSuccess(l10n.candidateFormLinkCopied);
      case null:
        return;
    }
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Builder(
      builder: (context) => AppButton(
        label: context.l10n.candidateFormLink,
        icon: LucideIcons.link,
        variant: AppButtonVariant.outline,
        size: AppButtonSize.small,
        expanded: false,
        onPressed: () => _open(context),
      ),
    ),
  );
}
