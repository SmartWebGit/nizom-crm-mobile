import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';

/// The submit of a form in a sheet, the same in every sheet: one request at a time, the refusal kept
/// for the error plate above the button and told with a buzz and a sound, and the sheet closed with
/// `true` once it went through (the screen that opened it then shows the toast).
///
/// Mix it into the sheet's `State` (or `ConsumerState`) and call [submitAndClose] from the button.
mixin SheetSubmit<T extends StatefulWidget> on State<T> {
  bool _submitting = false;
  Object? _submitError;

  /// A request is on its way: the button shows its spinner, the fields wait.
  bool get submitting => _submitting;

  /// What was refused last, for the error plate; `null` when there is nothing to show.
  Object? get submitError => _submitError;

  /// Takes the previous refusal off the screen and rebuilds, so a Save button that depends on the
  /// fields follows the edit. Call it when the person changes a field.
  void clearSubmitError() => setState(() => _submitError = null);

  /// Shows a refusal that did not come from a request (a file too big, a camera that failed).
  void showSubmitError(Object error) {
    setState(() => _submitError = error);
    refusedFormFeedback();
  }

  /// Sends [request] unless one is already on its way; closes the sheet with `true` on success and
  /// keeps the error for [submitError] otherwise.
  Future<void> submitAndClose(Future<void> Function() request) =>
      submitUnlessDeclined(() async {
        await request();
        return true;
      });

  /// Like [submitAndClose], for a request that may ask the person first (a busy mentor): when it
  /// answers `false`, nothing was sent and the sheet stays open with what was typed.
  Future<void> submitUnlessDeclined(Future<bool> Function() request) async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    try {
      final sent = await request();
      if (sent && mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) showSubmitError(error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
