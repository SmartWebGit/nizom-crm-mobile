import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';

/// What the contract form holds while it is filled: the period, the kinds of pay with their rates
/// and the note. The form owns it and disposes of it.
class PayrollContractDraft {
  PayrollContractDraft._({
    required this.kinds,
    required this.from,
    required this.to,
    String? note,
    List<PayrollComponent> pay = const [],
  }) : rates = {for (final kind in kinds) kind: TextEditingController()},
       note = TextEditingController(text: note) {
    for (final item in pay) {
      final rate = rates[item.kind];
      if (rate == null) continue;
      selected.add(item.kind);
      rate.text = formatAmountInput(item.rate);
      if (item.kind.hasWorkedDaysMode) byWorkedDays = item.fixedByWorkedDays;
    }
  }

  factory PayrollContractDraft.edit(
    PayrollContract contract, {
    required List<PayrollComponentKind> kinds,
  }) => PayrollContractDraft._(
    kinds: kinds,
    from: contract.effectiveFrom ?? parseDay(dushanbeToday())!,
    to: contract.effectiveTo,
    note: contract.description,
    pay: contract.components,
  );

  /// A new version from [from] (today by default). It starts with the pay of the version in force
  /// today: usually one rate of it changes. It ends before the next of [versions]: the server
  /// refuses an overlap.
  factory PayrollContractDraft.create({
    required List<PayrollComponentKind> kinds,
    required List<PayrollContract> versions,
    DateTime? from,
  }) {
    final start = from ?? parseDay(dushanbeToday())!;
    return PayrollContractDraft._(
      kinds: kinds,
      from: start,
      to: versions.lastFreeDay(start),
      pay: versions.current?.components ?? const [],
    );
  }

  final List<PayrollComponentKind> kinds;
  final Map<PayrollComponentKind, TextEditingController> rates;
  final TextEditingController note;
  final Set<PayrollComponentKind> selected = {};
  DateTime from;
  DateTime? to;
  bool byWorkedDays = false;

  /// Everything the person can change, to compare with what the form was opened with.
  List<Object?> get values => [
    from,
    to,
    byWorkedDays,
    note.text,
    for (final kind in kinds) ...[selected.contains(kind), rates[kind]!.text],
  ];

  /// The version to send; the rates are checked by the form before.
  PayrollContractForm toForm() => PayrollContractForm(
    effectiveFrom: from,
    effectiveTo: to,
    components: [
      for (final kind in kinds)
        if (selected.contains(kind))
          PayrollComponent(
            kind: kind,
            rate: PayrollContractRules.parseRate(rates[kind]!.text)!,
            fixedByWorkedDays: kind.hasWorkedDaysMode && byWorkedDays,
          ),
    ],
    description: note.text,
  );

  void toggle(PayrollComponentKind kind) {
    if (!selected.remove(kind)) selected.add(kind);
  }

  void dispose() {
    for (final rate in rates.values) {
      rate.dispose();
    }
    note.dispose();
  }
}
