import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/sms/data/sms_templates_repository.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_template.dart';

/// The language whose texts are on screen; `null` — the branch's own, as the server picks it.
class SmsTemplatesLanguage extends Notifier<String?> {
  @override
  String? build() {
    // Another branch opens in its own language.
    ref.watch(centerIdFilterProvider);
    return null;
  }

  void set(String language) => state = language;
}

final smsTemplatesLanguageProvider =
    NotifierProvider.autoDispose<SmsTemplatesLanguage, String?>(
      SmsTemplatesLanguage.new,
    );

/// A SuperAdmin without a branch: only the switches work, in every branch at once.
final smsTemplatesAllBranchesProvider = Provider.autoDispose<bool>(
  (ref) =>
      ref.watch(centerIdFilterProvider) == null &&
      ref.watch(effectiveCenterIdProvider) == null,
);

/// The events with the branch's texts and switches.
final smsTemplatesProvider = FutureProvider.autoDispose<SmsTemplatesList>(
  (ref) => ref
      .watch(smsTemplatesRepositoryProvider)
      .getAll(
        centerId: ref.watch(centerIdFilterProvider),
        language: ref.watch(smsTemplatesLanguageProvider),
      ),
);

final smsTemplateActionsProvider = Provider<SmsTemplateActions>(
  SmsTemplateActions.new,
);

/// What the staff do with an automatic SMS; the list reloads after each change.
class SmsTemplateActions {
  SmsTemplateActions(this._ref);

  final Ref _ref;

  SmsTemplatesRepository get _repository =>
      _ref.read(smsTemplatesRepositoryProvider);

  int? get _centerId => _ref.read(centerIdFilterProvider);

  Future<void> toggle(SmsEventType event, bool enabled) async {
    await _repository.toggle(event, enabled, centerId: _centerId);
    _ref.invalidate(smsTemplatesProvider);
  }

  /// Saves the text in [language] — the language on screen, not always the branch's.
  Future<void> save(SmsEventType event, String body, String? language) async {
    await _repository.save(
      event,
      body,
      centerId: _centerId,
      language: language,
    );
    _ref.invalidate(smsTemplatesProvider);
  }

  Future<void> reset(SmsEventType event, String? language) async {
    await _repository.reset(event, centerId: _centerId, language: language);
    _ref.invalidate(smsTemplatesProvider);
  }

  Future<void> test(SmsEventType event, String phoneNumber) =>
      _repository.test(event, phoneNumber, centerId: _centerId);
}
