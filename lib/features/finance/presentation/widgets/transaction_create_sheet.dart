import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/transaction_draft.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_actions.dart';
import 'package:nizom_crm_mobile/features/students/domain/top_up_amount.dart';
import 'package:nizom_crm_mobile/features/students/presentation/amount_problem_message.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// "New income" / "New expense" (`POST /api/Transaction`): what for, how much, how and when, and
/// a description. It cannot be changed afterwards, so the sheet says so on top. One
/// `Idempotency-Key` per filled form.
class TransactionCreateSheet extends ConsumerStatefulWidget {
  const TransactionCreateSheet({super.key, required this.type});

  final CashFlowType type;

  /// The most one line takes (`transactions.md`, form checks).
  static const num maxAmount = 1000000;

  /// How a manual line is paid on the web: cash or online.
  static const List<PaymentMethod> methods = [
    PaymentMethod.cash,
    PaymentMethod.mobile,
  ];

  static Future<bool> show(BuildContext context, CashFlowType type) async {
    final done = await showAppSheet<bool>(
      context,
      builder: (_) => TransactionCreateSheet(type: type),
    );
    return done ?? false;
  }

  @override
  ConsumerState<TransactionCreateSheet> createState() =>
      _TransactionCreateSheetState();
}

class _TransactionCreateSheetState extends ConsumerState<TransactionCreateSheet>
    with SheetSubmit<TransactionCreateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _description = TextEditingController();
  final _notes = TextEditingController();
  final _reference = TextEditingController();
  TransactionCategory? _category;
  bool _categoryMissing = false;
  PaymentMethod _method = PaymentMethod.cash;
  late DateTime _date = _today();
  String? _idempotencyKey;

  static DateTime _today() => DateUtils.dateOnly(dushanbeNow());

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    _notes.dispose();
    _reference.dispose();
    super.dispose();
  }

  bool get _income => widget.type == CashFlowType.income;

  void _formChanged() {
    _idempotencyKey = null;
    clearSubmitError();
  }

  String? _amountError(AppLocalizations l10n, String? value) =>
      amountProblemMessage(
        l10n,
        topUpAmountProblem(value ?? '', max: TransactionCreateSheet.maxAmount),
        tooLarge: () =>
            l10n.txAmountTooLarge(formatTjs(TransactionCreateSheet.maxAmount)),
      );

  Future<void> _submit() async {
    final category = _category;
    setState(() => _categoryMissing = category == null);
    if (!validateForm(_formKey) || category == null) return;
    final amount = parseTopUpAmount(_amount.text);
    if (amount == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final key = _idempotencyKey ??= createIdempotencyKey();
    final draft = TransactionDraft(
      type: widget.type,
      category: category,
      amount: amount,
      date: _date,
      method: _method,
      description: _description.text.trim(),
      notes: _notes.text.trim(),
      reference: _reference.text.trim(),
    );
    await submitAndClose(() async {
      try {
        await ref.read(financeActionsProvider).book(draft, key);
        messenger.showSuccess(
          _income
              ? l10n.txIncomeBooked(formatTjs(amount))
              : l10n.txExpenseBooked(formatTjs(amount)),
          event: _income ? ToastEvent.moneyIn : ToastEvent.moneyOut,
        );
      } on ApiException catch (error) {
        if (error.code == idempotencyKeyReusedCode) _idempotencyKey = null;
        rethrow;
      }
    });
  }

  Widget _text(
    TextEditingController controller,
    String label,
    String hint, {
    required bool enabled,
    int maxLength = TransactionDraft.maxTextLength,
    int maxLines = 1,
  }) => AppTextField(
    controller: controller,
    label: label,
    hint: hint,
    enabled: enabled,
    maxLines: maxLines,
    inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
    onChanged: (_) => _formChanged(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    final enabled = !submitting && !isReadOnly;
    final categories = _income
        ? TransactionCategory.manualIncome
        : TransactionCategory.manualExpense;

    return AppSheetFrame(
      title: _income ? l10n.txCreateIncome : l10n.txCreateExpense,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.txCannotEdit,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.appColors.soft(AppTone.warning).foreground,
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppSelect<TransactionCategory>(
              label: l10n.txCategoryLabel,
              hint: l10n.txCategoryHint,
              labelAbove: true,
              enabled: enabled,
              value: _category,
              errorText: _categoryMissing ? l10n.txCategoryMissing : null,
              options: [
                for (final category in categories)
                  AppSelectOption(value: category, label: category.label(l10n)),
              ],
              onChanged: (category) {
                setState(() {
                  _category = category;
                  _categoryMissing = false;
                });
                _formChanged();
              },
            ),
            const SizedBox(height: AppSpacing.s4),
            AppTextField(
              controller: _amount,
              label: l10n.topUpAmountLabel,
              hint: '0',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [const AmountInputFormatter()],
              enabled: enabled,
              onChanged: (_) => _formChanged(),
              validator: (value) => _amountError(l10n, value),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppLabeledField(
              label: l10n.topUpMethodLabel,
              enabled: enabled,
              child: AppSegmented<PaymentMethod>(
                segments: [
                  for (final method in TransactionCreateSheet.methods)
                    AppSegment(
                      value: method,
                      label: method == PaymentMethod.cash
                          ? method.label(l10n)
                          : l10n.cashMethodOnline,
                    ),
                ],
                selected: _method,
                onChanged: (method) {
                  if (!enabled) return;
                  setState(() => _method = method);
                  _formChanged();
                },
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppDatePickerField(
              label: l10n.txDateLabel,
              value: _date,
              enabled: enabled,
              minDate: DateTime(2015),
              maxDate: _today(),
              onChanged: (date) {
                setState(() => _date = date);
                _formChanged();
              },
            ),
            const SizedBox(height: AppSpacing.s4),
            _text(
              _description,
              l10n.txDescriptionLabel,
              _income
                  ? l10n.txIncomeDescriptionHint
                  : l10n.txExpenseDescriptionHint,
              enabled: enabled,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.s4),
            _text(
              _notes,
              l10n.txNotesLabel,
              l10n.fieldOptional,
              enabled: enabled,
            ),
            const SizedBox(height: AppSpacing.s4),
            _text(
              _reference,
              l10n.txReferenceLabel,
              l10n.txReferenceHint,
              enabled: enabled,
              maxLength: TransactionDraft.maxReferenceLength,
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.s3),
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.txCreateError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: _income ? l10n.txSaveIncome : l10n.txSaveExpense,
              loading: submitting,
              locked: isReadOnly,
              onPressed: submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
