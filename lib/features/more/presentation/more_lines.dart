import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/more/domain/more_entry.dart';
import 'package:nizom_crm_mobile/features/more/presentation/more_entries.dart';

/// The entries [role] may open, by section, sections in their order; an empty section is left out.
/// [except]: entries that stand elsewhere (the pinned ones).
Map<MoreSection, List<MoreEntry>> visibleMoreEntries(
  Role role, {
  Set<MoreEntry> except = const {},
}) {
  final sections = <MoreSection, List<MoreEntry>>{};
  for (final section in MoreSection.values) {
    final entries = [
      for (final entry in moreEntries)
        if (entry.section == section &&
            entry.shownTo(role) &&
            !except.contains(entry))
          entry,
    ];
    if (entries.isNotEmpty) sections[section] = entries;
  }
  return sections;
}

/// "More" of [role] as it is drawn: the entries at [pins] in the order they were pinned, then the
/// others by section. A path the role may not open (any more) is skipped.
({List<MoreEntry> pinned, Map<MoreSection, List<MoreEntry>> sections})
moreLines(Role role, {required List<String> pins}) {
  final shown = {
    for (final entry in moreEntries)
      if (entry.shownTo(role)) entry.path: entry,
  };
  final pinned = [for (final path in pins) ?shown[path]];
  return (
    pinned: pinned,
    sections: visibleMoreEntries(role, except: pinned.toSet()),
  );
}
