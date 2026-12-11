import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The level of knowledge in words. A new one is added here only.
extension KnowledgeLevelLabel on KnowledgeLevel {
  String label(AppLocalizations l10n) => switch (this) {
    KnowledgeLevel.beginner => l10n.knowledgeLevelBeginner,
    KnowledgeLevel.intermediate => l10n.knowledgeLevelIntermediate,
    KnowledgeLevel.advanced => l10n.knowledgeLevelAdvanced,
  };
}
