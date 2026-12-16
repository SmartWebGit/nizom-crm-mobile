import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/settings/data/notification_settings_repository.dart';
import 'package:nizom_crm_mobile/features/settings/data/receipt_printers_repository.dart';
import 'package:nizom_crm_mobile/features/settings/domain/notification_setting.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_agent.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_settings.dart';

/// The branch the settings are of: the own one, or the SuperAdmin's picked one. `null` — a
/// SuperAdmin on "all branches": these settings are of one branch only.
final settingsHasBranchProvider = Provider.autoDispose<bool>(
  (ref) => ref.watch(effectiveCenterIdProvider) != null,
);

final notificationSettingsProvider =
    FutureProvider.autoDispose<List<NotificationSetting>>(
      (ref) => ref
          .watch(notificationSettingsRepositoryProvider)
          .getAll(centerId: ref.watch(centerIdFilterProvider)),
    );

final receiptAgentsProvider = FutureProvider.autoDispose<List<ReceiptAgent>>(
  (ref) => ref
      .watch(receiptPrintersRepositoryProvider)
      .agents(centerId: ref.watch(centerIdFilterProvider)),
);

final receiptSettingsProvider = FutureProvider.autoDispose<ReceiptSettings>(
  (ref) => ref
      .watch(receiptPrintersRepositoryProvider)
      .settings(centerId: ref.watch(centerIdFilterProvider)),
);

final settingsActionsProvider = Provider<SettingsActions>(SettingsActions.new);

/// What a Manager (and a SuperAdmin) change in the branch's settings; each list reloads after.
class SettingsActions {
  SettingsActions(this._ref);

  final Ref _ref;

  int? get _centerId => _ref.read(centerIdFilterProvider);

  ReceiptPrintersRepository get _printers =>
      _ref.read(receiptPrintersRepositoryProvider);

  Future<void> setNotification(String type, bool enabled) async {
    await _ref
        .read(notificationSettingsRepositoryProvider)
        .setEnabled(type, enabled, centerId: _centerId);
    _ref.invalidate(notificationSettingsProvider);
  }

  Future<ReceiptPairingCode> pairingCode() =>
      _printers.pairingCode(centerId: _centerId);

  Future<void> renamePrinter(int id, String name) async {
    await _printers.rename(id, name, centerId: _centerId);
    _ref.invalidate(receiptAgentsProvider);
  }

  Future<void> disconnectPrinter(int id) async {
    await _printers.disconnect(id, centerId: _centerId);
    _ref.invalidate(receiptAgentsProvider);
  }

  Future<void> testPrint(int id) =>
      _printers.testPrint(id, centerId: _centerId);

  Future<void> saveReceipt(ReceiptSettings settings) async {
    await _printers.saveSettings(settings, centerId: _centerId);
    _ref.invalidate(receiptSettingsProvider);
  }

  Future<List<int>> previewReceipt(ReceiptSettings settings) =>
      _printers.preview(settings, centerId: _centerId);
}
