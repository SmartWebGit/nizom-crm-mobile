import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// What the journal shows at once: a calendar month (`JournalMonth`) or, for a cluster subgroup that
/// studies "by dates", a lesson block (`JournalBlock`). The screens know only this type, so another
/// way to split the journal is one more class.
abstract interface class JournalPeriod {
  /// The first and the last day, both included.
  DateTime get from;
  DateTime get to;

  /// The query parameters that ask the server for this period.
  Map<String, dynamic> get query;

  /// "November 2026", "Block 2: 15–20 December".
  String label(AppLocalizations l10n);

  /// Where a side button of the day leads when it leaves this period's neighbour, in a word or two:
  /// "Nov", "15 Dec". [last]: to the last lesson of the period, else to the first one.
  String stepLabel(AppLocalizations l10n, {required bool last});
}
