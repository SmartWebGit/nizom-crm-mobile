// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'monthly_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MonthlyReport {

@JsonKey(readValue: _object) MonthlySummary get summary;@JsonKey(readValue: _object) MonthlyCashFlow get cashFlow;@JsonKey(readValue: _object) MonthlyTuition get tuition;@JsonKey(readValue: _object) MonthlyWallet get wallet;@JsonKey(readValue: _object) MonthlyDebtors get debtors;/// `null` for an Admin: salaries are hidden from them (`api/salary-visibility.md`).
 MonthlyPayroll? get payroll;@JsonKey(readValue: _object) MonthlyWrittenOff get writtenOff;@JsonKey(readValue: _object) MonthlyReconciliation get reconciliation;@JsonKey(fromJson: nonEmptyString) String? get notice;
/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyReportCopyWith<MonthlyReport> get copyWith => _$MonthlyReportCopyWithImpl<MonthlyReport>(this as MonthlyReport, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyReport&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.cashFlow, _this.cashFlow) || other.cashFlow == _this.cashFlow)&&(identical(other.tuition, _this.tuition) || other.tuition == _this.tuition)&&(identical(other.wallet, _this.wallet) || other.wallet == _this.wallet)&&(identical(other.debtors, _this.debtors) || other.debtors == _this.debtors)&&(identical(other.payroll, _this.payroll) || other.payroll == _this.payroll)&&(identical(other.writtenOff, _this.writtenOff) || other.writtenOff == _this.writtenOff)&&(identical(other.reconciliation, _this.reconciliation) || other.reconciliation == _this.reconciliation)&&(identical(other.notice, _this.notice) || other.notice == _this.notice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyReport;
  return Object.hash(runtimeType,_this.summary,_this.cashFlow,_this.tuition,_this.wallet,_this.debtors,_this.payroll,_this.writtenOff,_this.reconciliation,_this.notice);
}

@override
String toString() {
  final _this = this as MonthlyReport;
  return 'MonthlyReport(summary: ${_this.summary}, cashFlow: ${_this.cashFlow}, tuition: ${_this.tuition}, wallet: ${_this.wallet}, debtors: ${_this.debtors}, payroll: ${_this.payroll}, writtenOff: ${_this.writtenOff}, reconciliation: ${_this.reconciliation}, notice: ${_this.notice})';
}


}

/// @nodoc
abstract mixin class $MonthlyReportCopyWith<$Res>  {
  factory $MonthlyReportCopyWith(MonthlyReport value, $Res Function(MonthlyReport) _then) = _$MonthlyReportCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: _object) MonthlySummary summary,@JsonKey(readValue: _object) MonthlyCashFlow cashFlow,@JsonKey(readValue: _object) MonthlyTuition tuition,@JsonKey(readValue: _object) MonthlyWallet wallet,@JsonKey(readValue: _object) MonthlyDebtors debtors, MonthlyPayroll? payroll,@JsonKey(readValue: _object) MonthlyWrittenOff writtenOff,@JsonKey(readValue: _object) MonthlyReconciliation reconciliation,@JsonKey(fromJson: nonEmptyString) String? notice
});


$MonthlySummaryCopyWith<$Res> get summary;$MonthlyCashFlowCopyWith<$Res> get cashFlow;$MonthlyTuitionCopyWith<$Res> get tuition;$MonthlyWalletCopyWith<$Res> get wallet;$MonthlyDebtorsCopyWith<$Res> get debtors;$MonthlyPayrollCopyWith<$Res>? get payroll;$MonthlyWrittenOffCopyWith<$Res> get writtenOff;$MonthlyReconciliationCopyWith<$Res> get reconciliation;

}
/// @nodoc
class _$MonthlyReportCopyWithImpl<$Res>
    implements $MonthlyReportCopyWith<$Res> {
  _$MonthlyReportCopyWithImpl(this._self, this._then);

  final MonthlyReport _self;
  final $Res Function(MonthlyReport) _then;

/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? cashFlow = null,Object? tuition = null,Object? wallet = null,Object? debtors = null,Object? payroll = freezed,Object? writtenOff = null,Object? reconciliation = null,Object? notice = freezed,}) {
  return _then(MonthlyReport(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as MonthlySummary,cashFlow: null == cashFlow ? _self.cashFlow : cashFlow // ignore: cast_nullable_to_non_nullable
as MonthlyCashFlow,tuition: null == tuition ? _self.tuition : tuition // ignore: cast_nullable_to_non_nullable
as MonthlyTuition,wallet: null == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as MonthlyWallet,debtors: null == debtors ? _self.debtors : debtors // ignore: cast_nullable_to_non_nullable
as MonthlyDebtors,payroll: freezed == payroll ? _self.payroll : payroll // ignore: cast_nullable_to_non_nullable
as MonthlyPayroll?,writtenOff: null == writtenOff ? _self.writtenOff : writtenOff // ignore: cast_nullable_to_non_nullable
as MonthlyWrittenOff,reconciliation: null == reconciliation ? _self.reconciliation : reconciliation // ignore: cast_nullable_to_non_nullable
as MonthlyReconciliation,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlySummaryCopyWith<$Res> get summary {
  
  return $MonthlySummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyCashFlowCopyWith<$Res> get cashFlow {
  
  return $MonthlyCashFlowCopyWith<$Res>(_self.cashFlow, (value) {
    return _then(_self.copyWith(cashFlow: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyTuitionCopyWith<$Res> get tuition {
  
  return $MonthlyTuitionCopyWith<$Res>(_self.tuition, (value) {
    return _then(_self.copyWith(tuition: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyWalletCopyWith<$Res> get wallet {
  
  return $MonthlyWalletCopyWith<$Res>(_self.wallet, (value) {
    return _then(_self.copyWith(wallet: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyDebtorsCopyWith<$Res> get debtors {
  
  return $MonthlyDebtorsCopyWith<$Res>(_self.debtors, (value) {
    return _then(_self.copyWith(debtors: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyPayrollCopyWith<$Res>? get payroll {
    if (_self.payroll == null) {
    return null;
  }

  return $MonthlyPayrollCopyWith<$Res>(_self.payroll!, (value) {
    return _then(_self.copyWith(payroll: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyWrittenOffCopyWith<$Res> get writtenOff {
  
  return $MonthlyWrittenOffCopyWith<$Res>(_self.writtenOff, (value) {
    return _then(_self.copyWith(writtenOff: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyReconciliationCopyWith<$Res> get reconciliation {
  
  return $MonthlyReconciliationCopyWith<$Res>(_self.reconciliation, (value) {
    return _then(_self.copyWith(reconciliation: value));
  });
}
}


/// Adds pattern-matching-related methods to [MonthlyReport].
extension MonthlyReportPatterns on MonthlyReport {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyReport() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyReport value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyReport():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyReport value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyReport() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: _object)  MonthlySummary summary, @JsonKey(readValue: _object)  MonthlyCashFlow cashFlow, @JsonKey(readValue: _object)  MonthlyTuition tuition, @JsonKey(readValue: _object)  MonthlyWallet wallet, @JsonKey(readValue: _object)  MonthlyDebtors debtors,  MonthlyPayroll? payroll, @JsonKey(readValue: _object)  MonthlyWrittenOff writtenOff, @JsonKey(readValue: _object)  MonthlyReconciliation reconciliation, @JsonKey(fromJson: nonEmptyString)  String? notice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyReport() when $default != null:
return $default(_that.summary,_that.cashFlow,_that.tuition,_that.wallet,_that.debtors,_that.payroll,_that.writtenOff,_that.reconciliation,_that.notice);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: _object)  MonthlySummary summary, @JsonKey(readValue: _object)  MonthlyCashFlow cashFlow, @JsonKey(readValue: _object)  MonthlyTuition tuition, @JsonKey(readValue: _object)  MonthlyWallet wallet, @JsonKey(readValue: _object)  MonthlyDebtors debtors,  MonthlyPayroll? payroll, @JsonKey(readValue: _object)  MonthlyWrittenOff writtenOff, @JsonKey(readValue: _object)  MonthlyReconciliation reconciliation, @JsonKey(fromJson: nonEmptyString)  String? notice)  $default,) {final _that = this;
switch (_that) {
case _MonthlyReport():
return $default(_that.summary,_that.cashFlow,_that.tuition,_that.wallet,_that.debtors,_that.payroll,_that.writtenOff,_that.reconciliation,_that.notice);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: _object)  MonthlySummary summary, @JsonKey(readValue: _object)  MonthlyCashFlow cashFlow, @JsonKey(readValue: _object)  MonthlyTuition tuition, @JsonKey(readValue: _object)  MonthlyWallet wallet, @JsonKey(readValue: _object)  MonthlyDebtors debtors,  MonthlyPayroll? payroll, @JsonKey(readValue: _object)  MonthlyWrittenOff writtenOff, @JsonKey(readValue: _object)  MonthlyReconciliation reconciliation, @JsonKey(fromJson: nonEmptyString)  String? notice)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyReport() when $default != null:
return $default(_that.summary,_that.cashFlow,_that.tuition,_that.wallet,_that.debtors,_that.payroll,_that.writtenOff,_that.reconciliation,_that.notice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyReport implements MonthlyReport {
  const _MonthlyReport({@JsonKey(readValue: _object) required this.summary, @JsonKey(readValue: _object) required this.cashFlow, @JsonKey(readValue: _object) required this.tuition, @JsonKey(readValue: _object) required this.wallet, @JsonKey(readValue: _object) required this.debtors, this.payroll, @JsonKey(readValue: _object) required this.writtenOff, @JsonKey(readValue: _object) required this.reconciliation, @JsonKey(fromJson: nonEmptyString) this.notice});
  factory _MonthlyReport.fromJson(Map<String, dynamic> json) => _$MonthlyReportFromJson(json);

@override@JsonKey(readValue: _object) final  MonthlySummary summary;
@override@JsonKey(readValue: _object) final  MonthlyCashFlow cashFlow;
@override@JsonKey(readValue: _object) final  MonthlyTuition tuition;
@override@JsonKey(readValue: _object) final  MonthlyWallet wallet;
@override@JsonKey(readValue: _object) final  MonthlyDebtors debtors;
/// `null` for an Admin: salaries are hidden from them (`api/salary-visibility.md`).
@override final  MonthlyPayroll? payroll;
@override@JsonKey(readValue: _object) final  MonthlyWrittenOff writtenOff;
@override@JsonKey(readValue: _object) final  MonthlyReconciliation reconciliation;
@override@JsonKey(fromJson: nonEmptyString) final  String? notice;

/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyReportCopyWith<_MonthlyReport> get copyWith => __$MonthlyReportCopyWithImpl<_MonthlyReport>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyReport&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.cashFlow, cashFlow) || other.cashFlow == cashFlow)&&(identical(other.tuition, tuition) || other.tuition == tuition)&&(identical(other.wallet, wallet) || other.wallet == wallet)&&(identical(other.debtors, debtors) || other.debtors == debtors)&&(identical(other.payroll, payroll) || other.payroll == payroll)&&(identical(other.writtenOff, writtenOff) || other.writtenOff == writtenOff)&&(identical(other.reconciliation, reconciliation) || other.reconciliation == reconciliation)&&(identical(other.notice, notice) || other.notice == notice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,summary,cashFlow,tuition,wallet,debtors,payroll,writtenOff,reconciliation,notice);
}

@override
String toString() {
    return 'MonthlyReport(summary: $summary, cashFlow: $cashFlow, tuition: $tuition, wallet: $wallet, debtors: $debtors, payroll: $payroll, writtenOff: $writtenOff, reconciliation: $reconciliation, notice: $notice)';
}


}

/// @nodoc
abstract mixin class _$MonthlyReportCopyWith<$Res> implements $MonthlyReportCopyWith<$Res> {
  factory _$MonthlyReportCopyWith(_MonthlyReport value, $Res Function(_MonthlyReport) _then) = __$MonthlyReportCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: _object) MonthlySummary summary,@JsonKey(readValue: _object) MonthlyCashFlow cashFlow,@JsonKey(readValue: _object) MonthlyTuition tuition,@JsonKey(readValue: _object) MonthlyWallet wallet,@JsonKey(readValue: _object) MonthlyDebtors debtors, MonthlyPayroll? payroll,@JsonKey(readValue: _object) MonthlyWrittenOff writtenOff,@JsonKey(readValue: _object) MonthlyReconciliation reconciliation,@JsonKey(fromJson: nonEmptyString) String? notice
});


@override $MonthlySummaryCopyWith<$Res> get summary;@override $MonthlyCashFlowCopyWith<$Res> get cashFlow;@override $MonthlyTuitionCopyWith<$Res> get tuition;@override $MonthlyWalletCopyWith<$Res> get wallet;@override $MonthlyDebtorsCopyWith<$Res> get debtors;@override $MonthlyPayrollCopyWith<$Res>? get payroll;@override $MonthlyWrittenOffCopyWith<$Res> get writtenOff;@override $MonthlyReconciliationCopyWith<$Res> get reconciliation;

}
/// @nodoc
class __$MonthlyReportCopyWithImpl<$Res>
    implements _$MonthlyReportCopyWith<$Res> {
  __$MonthlyReportCopyWithImpl(this._self, this._then);

  final _MonthlyReport _self;
  final $Res Function(_MonthlyReport) _then;

/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? cashFlow = null,Object? tuition = null,Object? wallet = null,Object? debtors = null,Object? payroll = freezed,Object? writtenOff = null,Object? reconciliation = null,Object? notice = freezed,}) {
  return _then(_MonthlyReport(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as MonthlySummary,cashFlow: null == cashFlow ? _self.cashFlow : cashFlow // ignore: cast_nullable_to_non_nullable
as MonthlyCashFlow,tuition: null == tuition ? _self.tuition : tuition // ignore: cast_nullable_to_non_nullable
as MonthlyTuition,wallet: null == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as MonthlyWallet,debtors: null == debtors ? _self.debtors : debtors // ignore: cast_nullable_to_non_nullable
as MonthlyDebtors,payroll: freezed == payroll ? _self.payroll : payroll // ignore: cast_nullable_to_non_nullable
as MonthlyPayroll?,writtenOff: null == writtenOff ? _self.writtenOff : writtenOff // ignore: cast_nullable_to_non_nullable
as MonthlyWrittenOff,reconciliation: null == reconciliation ? _self.reconciliation : reconciliation // ignore: cast_nullable_to_non_nullable
as MonthlyReconciliation,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlySummaryCopyWith<$Res> get summary {
  
  return $MonthlySummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyCashFlowCopyWith<$Res> get cashFlow {
  
  return $MonthlyCashFlowCopyWith<$Res>(_self.cashFlow, (value) {
    return _then(_self.copyWith(cashFlow: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyTuitionCopyWith<$Res> get tuition {
  
  return $MonthlyTuitionCopyWith<$Res>(_self.tuition, (value) {
    return _then(_self.copyWith(tuition: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyWalletCopyWith<$Res> get wallet {
  
  return $MonthlyWalletCopyWith<$Res>(_self.wallet, (value) {
    return _then(_self.copyWith(wallet: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyDebtorsCopyWith<$Res> get debtors {
  
  return $MonthlyDebtorsCopyWith<$Res>(_self.debtors, (value) {
    return _then(_self.copyWith(debtors: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyPayrollCopyWith<$Res>? get payroll {
    if (_self.payroll == null) {
    return null;
  }

  return $MonthlyPayrollCopyWith<$Res>(_self.payroll!, (value) {
    return _then(_self.copyWith(payroll: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyWrittenOffCopyWith<$Res> get writtenOff {
  
  return $MonthlyWrittenOffCopyWith<$Res>(_self.writtenOff, (value) {
    return _then(_self.copyWith(writtenOff: value));
  });
}/// Create a copy of MonthlyReport
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MonthlyReconciliationCopyWith<$Res> get reconciliation {
  
  return $MonthlyReconciliationCopyWith<$Res>(_self.reconciliation, (value) {
    return _then(_self.copyWith(reconciliation: value));
  });
}
}


/// @nodoc
mixin _$MonthlySummary {

 num get cashIncome; num get cashExpense;/// `null` for an Admin: without salaries the difference would mislead.
 num? get netCashFlow; num get tuitionDue; num get tuitionSettled; num get totalDebt; num get collectionRate; num get closingWalletBalance;
/// Create a copy of MonthlySummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlySummaryCopyWith<MonthlySummary> get copyWith => _$MonthlySummaryCopyWithImpl<MonthlySummary>(this as MonthlySummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlySummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlySummary&&(identical(other.cashIncome, _this.cashIncome) || other.cashIncome == _this.cashIncome)&&(identical(other.cashExpense, _this.cashExpense) || other.cashExpense == _this.cashExpense)&&(identical(other.netCashFlow, _this.netCashFlow) || other.netCashFlow == _this.netCashFlow)&&(identical(other.tuitionDue, _this.tuitionDue) || other.tuitionDue == _this.tuitionDue)&&(identical(other.tuitionSettled, _this.tuitionSettled) || other.tuitionSettled == _this.tuitionSettled)&&(identical(other.totalDebt, _this.totalDebt) || other.totalDebt == _this.totalDebt)&&(identical(other.collectionRate, _this.collectionRate) || other.collectionRate == _this.collectionRate)&&(identical(other.closingWalletBalance, _this.closingWalletBalance) || other.closingWalletBalance == _this.closingWalletBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlySummary;
  return Object.hash(runtimeType,_this.cashIncome,_this.cashExpense,_this.netCashFlow,_this.tuitionDue,_this.tuitionSettled,_this.totalDebt,_this.collectionRate,_this.closingWalletBalance);
}

@override
String toString() {
  final _this = this as MonthlySummary;
  return 'MonthlySummary(cashIncome: ${_this.cashIncome}, cashExpense: ${_this.cashExpense}, netCashFlow: ${_this.netCashFlow}, tuitionDue: ${_this.tuitionDue}, tuitionSettled: ${_this.tuitionSettled}, totalDebt: ${_this.totalDebt}, collectionRate: ${_this.collectionRate}, closingWalletBalance: ${_this.closingWalletBalance})';
}


}

/// @nodoc
abstract mixin class $MonthlySummaryCopyWith<$Res>  {
  factory $MonthlySummaryCopyWith(MonthlySummary value, $Res Function(MonthlySummary) _then) = _$MonthlySummaryCopyWithImpl;
@useResult
$Res call({
 num cashIncome, num cashExpense, num? netCashFlow, num tuitionDue, num tuitionSettled, num totalDebt, num collectionRate, num closingWalletBalance
});




}
/// @nodoc
class _$MonthlySummaryCopyWithImpl<$Res>
    implements $MonthlySummaryCopyWith<$Res> {
  _$MonthlySummaryCopyWithImpl(this._self, this._then);

  final MonthlySummary _self;
  final $Res Function(MonthlySummary) _then;

/// Create a copy of MonthlySummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cashIncome = null,Object? cashExpense = null,Object? netCashFlow = freezed,Object? tuitionDue = null,Object? tuitionSettled = null,Object? totalDebt = null,Object? collectionRate = null,Object? closingWalletBalance = null,}) {
  return _then(MonthlySummary(
cashIncome: null == cashIncome ? _self.cashIncome : cashIncome // ignore: cast_nullable_to_non_nullable
as num,cashExpense: null == cashExpense ? _self.cashExpense : cashExpense // ignore: cast_nullable_to_non_nullable
as num,netCashFlow: freezed == netCashFlow ? _self.netCashFlow : netCashFlow // ignore: cast_nullable_to_non_nullable
as num?,tuitionDue: null == tuitionDue ? _self.tuitionDue : tuitionDue // ignore: cast_nullable_to_non_nullable
as num,tuitionSettled: null == tuitionSettled ? _self.tuitionSettled : tuitionSettled // ignore: cast_nullable_to_non_nullable
as num,totalDebt: null == totalDebt ? _self.totalDebt : totalDebt // ignore: cast_nullable_to_non_nullable
as num,collectionRate: null == collectionRate ? _self.collectionRate : collectionRate // ignore: cast_nullable_to_non_nullable
as num,closingWalletBalance: null == closingWalletBalance ? _self.closingWalletBalance : closingWalletBalance // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlySummary].
extension MonthlySummaryPatterns on MonthlySummary {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlySummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlySummary() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlySummary value)  $default,){
final _that = this;
switch (_that) {
case _MonthlySummary():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlySummary value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlySummary() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num cashIncome,  num cashExpense,  num? netCashFlow,  num tuitionDue,  num tuitionSettled,  num totalDebt,  num collectionRate,  num closingWalletBalance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlySummary() when $default != null:
return $default(_that.cashIncome,_that.cashExpense,_that.netCashFlow,_that.tuitionDue,_that.tuitionSettled,_that.totalDebt,_that.collectionRate,_that.closingWalletBalance);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num cashIncome,  num cashExpense,  num? netCashFlow,  num tuitionDue,  num tuitionSettled,  num totalDebt,  num collectionRate,  num closingWalletBalance)  $default,) {final _that = this;
switch (_that) {
case _MonthlySummary():
return $default(_that.cashIncome,_that.cashExpense,_that.netCashFlow,_that.tuitionDue,_that.tuitionSettled,_that.totalDebt,_that.collectionRate,_that.closingWalletBalance);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num cashIncome,  num cashExpense,  num? netCashFlow,  num tuitionDue,  num tuitionSettled,  num totalDebt,  num collectionRate,  num closingWalletBalance)?  $default,) {final _that = this;
switch (_that) {
case _MonthlySummary() when $default != null:
return $default(_that.cashIncome,_that.cashExpense,_that.netCashFlow,_that.tuitionDue,_that.tuitionSettled,_that.totalDebt,_that.collectionRate,_that.closingWalletBalance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlySummary implements MonthlySummary {
  const _MonthlySummary({this.cashIncome = 0, this.cashExpense = 0, this.netCashFlow, this.tuitionDue = 0, this.tuitionSettled = 0, this.totalDebt = 0, this.collectionRate = 0, this.closingWalletBalance = 0});
  factory _MonthlySummary.fromJson(Map<String, dynamic> json) => _$MonthlySummaryFromJson(json);

@override@JsonKey() final  num cashIncome;
@override@JsonKey() final  num cashExpense;
/// `null` for an Admin: without salaries the difference would mislead.
@override final  num? netCashFlow;
@override@JsonKey() final  num tuitionDue;
@override@JsonKey() final  num tuitionSettled;
@override@JsonKey() final  num totalDebt;
@override@JsonKey() final  num collectionRate;
@override@JsonKey() final  num closingWalletBalance;

/// Create a copy of MonthlySummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlySummaryCopyWith<_MonthlySummary> get copyWith => __$MonthlySummaryCopyWithImpl<_MonthlySummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlySummary&&(identical(other.cashIncome, cashIncome) || other.cashIncome == cashIncome)&&(identical(other.cashExpense, cashExpense) || other.cashExpense == cashExpense)&&(identical(other.netCashFlow, netCashFlow) || other.netCashFlow == netCashFlow)&&(identical(other.tuitionDue, tuitionDue) || other.tuitionDue == tuitionDue)&&(identical(other.tuitionSettled, tuitionSettled) || other.tuitionSettled == tuitionSettled)&&(identical(other.totalDebt, totalDebt) || other.totalDebt == totalDebt)&&(identical(other.collectionRate, collectionRate) || other.collectionRate == collectionRate)&&(identical(other.closingWalletBalance, closingWalletBalance) || other.closingWalletBalance == closingWalletBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,cashIncome,cashExpense,netCashFlow,tuitionDue,tuitionSettled,totalDebt,collectionRate,closingWalletBalance);
}

@override
String toString() {
    return 'MonthlySummary(cashIncome: $cashIncome, cashExpense: $cashExpense, netCashFlow: $netCashFlow, tuitionDue: $tuitionDue, tuitionSettled: $tuitionSettled, totalDebt: $totalDebt, collectionRate: $collectionRate, closingWalletBalance: $closingWalletBalance)';
}


}

/// @nodoc
abstract mixin class _$MonthlySummaryCopyWith<$Res> implements $MonthlySummaryCopyWith<$Res> {
  factory _$MonthlySummaryCopyWith(_MonthlySummary value, $Res Function(_MonthlySummary) _then) = __$MonthlySummaryCopyWithImpl;
@override @useResult
$Res call({
 num cashIncome, num cashExpense, num? netCashFlow, num tuitionDue, num tuitionSettled, num totalDebt, num collectionRate, num closingWalletBalance
});




}
/// @nodoc
class __$MonthlySummaryCopyWithImpl<$Res>
    implements _$MonthlySummaryCopyWith<$Res> {
  __$MonthlySummaryCopyWithImpl(this._self, this._then);

  final _MonthlySummary _self;
  final $Res Function(_MonthlySummary) _then;

/// Create a copy of MonthlySummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cashIncome = null,Object? cashExpense = null,Object? netCashFlow = freezed,Object? tuitionDue = null,Object? tuitionSettled = null,Object? totalDebt = null,Object? collectionRate = null,Object? closingWalletBalance = null,}) {
  return _then(_MonthlySummary(
cashIncome: null == cashIncome ? _self.cashIncome : cashIncome // ignore: cast_nullable_to_non_nullable
as num,cashExpense: null == cashExpense ? _self.cashExpense : cashExpense // ignore: cast_nullable_to_non_nullable
as num,netCashFlow: freezed == netCashFlow ? _self.netCashFlow : netCashFlow // ignore: cast_nullable_to_non_nullable
as num?,tuitionDue: null == tuitionDue ? _self.tuitionDue : tuitionDue // ignore: cast_nullable_to_non_nullable
as num,tuitionSettled: null == tuitionSettled ? _self.tuitionSettled : tuitionSettled // ignore: cast_nullable_to_non_nullable
as num,totalDebt: null == totalDebt ? _self.totalDebt : totalDebt // ignore: cast_nullable_to_non_nullable
as num,collectionRate: null == collectionRate ? _self.collectionRate : collectionRate // ignore: cast_nullable_to_non_nullable
as num,closingWalletBalance: null == closingWalletBalance ? _self.closingWalletBalance : closingWalletBalance // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$MonthlyCashFlow {

@JsonKey(readValue: objectList) List<MonthlyCashItem> get incomeItems;@JsonKey(readValue: objectList) List<MonthlyCashItem> get expenseItems;
/// Create a copy of MonthlyCashFlow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyCashFlowCopyWith<MonthlyCashFlow> get copyWith => _$MonthlyCashFlowCopyWithImpl<MonthlyCashFlow>(this as MonthlyCashFlow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyCashFlow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyCashFlow&&const DeepCollectionEquality().equals(other.incomeItems, _this.incomeItems)&&const DeepCollectionEquality().equals(other.expenseItems, _this.expenseItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyCashFlow;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.incomeItems),const DeepCollectionEquality().hash(_this.expenseItems));
}

@override
String toString() {
  final _this = this as MonthlyCashFlow;
  return 'MonthlyCashFlow(incomeItems: ${_this.incomeItems}, expenseItems: ${_this.expenseItems})';
}


}

/// @nodoc
abstract mixin class $MonthlyCashFlowCopyWith<$Res>  {
  factory $MonthlyCashFlowCopyWith(MonthlyCashFlow value, $Res Function(MonthlyCashFlow) _then) = _$MonthlyCashFlowCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: objectList) List<MonthlyCashItem> incomeItems,@JsonKey(readValue: objectList) List<MonthlyCashItem> expenseItems
});




}
/// @nodoc
class _$MonthlyCashFlowCopyWithImpl<$Res>
    implements $MonthlyCashFlowCopyWith<$Res> {
  _$MonthlyCashFlowCopyWithImpl(this._self, this._then);

  final MonthlyCashFlow _self;
  final $Res Function(MonthlyCashFlow) _then;

/// Create a copy of MonthlyCashFlow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? incomeItems = null,Object? expenseItems = null,}) {
  return _then(MonthlyCashFlow(
incomeItems: null == incomeItems ? _self.incomeItems : incomeItems // ignore: cast_nullable_to_non_nullable
as List<MonthlyCashItem>,expenseItems: null == expenseItems ? _self.expenseItems : expenseItems // ignore: cast_nullable_to_non_nullable
as List<MonthlyCashItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyCashFlow].
extension MonthlyCashFlowPatterns on MonthlyCashFlow {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyCashFlow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyCashFlow() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyCashFlow value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyCashFlow():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyCashFlow value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyCashFlow() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: objectList)  List<MonthlyCashItem> incomeItems, @JsonKey(readValue: objectList)  List<MonthlyCashItem> expenseItems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyCashFlow() when $default != null:
return $default(_that.incomeItems,_that.expenseItems);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: objectList)  List<MonthlyCashItem> incomeItems, @JsonKey(readValue: objectList)  List<MonthlyCashItem> expenseItems)  $default,) {final _that = this;
switch (_that) {
case _MonthlyCashFlow():
return $default(_that.incomeItems,_that.expenseItems);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: objectList)  List<MonthlyCashItem> incomeItems, @JsonKey(readValue: objectList)  List<MonthlyCashItem> expenseItems)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyCashFlow() when $default != null:
return $default(_that.incomeItems,_that.expenseItems);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyCashFlow implements MonthlyCashFlow {
  const _MonthlyCashFlow({@JsonKey(readValue: objectList)  List<MonthlyCashItem> incomeItems = const <MonthlyCashItem>[], @JsonKey(readValue: objectList)  List<MonthlyCashItem> expenseItems = const <MonthlyCashItem>[]}): _incomeItems = incomeItems,_expenseItems = expenseItems;
  factory _MonthlyCashFlow.fromJson(Map<String, dynamic> json) => _$MonthlyCashFlowFromJson(json);

 final  List<MonthlyCashItem> _incomeItems;
@override@JsonKey(readValue: objectList) List<MonthlyCashItem> get incomeItems {
  if (_incomeItems is EqualUnmodifiableListView) return _incomeItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_incomeItems);
}

 final  List<MonthlyCashItem> _expenseItems;
@override@JsonKey(readValue: objectList) List<MonthlyCashItem> get expenseItems {
  if (_expenseItems is EqualUnmodifiableListView) return _expenseItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expenseItems);
}


/// Create a copy of MonthlyCashFlow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyCashFlowCopyWith<_MonthlyCashFlow> get copyWith => __$MonthlyCashFlowCopyWithImpl<_MonthlyCashFlow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyCashFlow&&const DeepCollectionEquality().equals(other.incomeItems, _incomeItems)&&const DeepCollectionEquality().equals(other.expenseItems, _expenseItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_incomeItems),const DeepCollectionEquality().hash(_expenseItems));
}

@override
String toString() {
    return 'MonthlyCashFlow(incomeItems: $incomeItems, expenseItems: $expenseItems)';
}


}

/// @nodoc
abstract mixin class _$MonthlyCashFlowCopyWith<$Res> implements $MonthlyCashFlowCopyWith<$Res> {
  factory _$MonthlyCashFlowCopyWith(_MonthlyCashFlow value, $Res Function(_MonthlyCashFlow) _then) = __$MonthlyCashFlowCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: objectList) List<MonthlyCashItem> incomeItems,@JsonKey(readValue: objectList) List<MonthlyCashItem> expenseItems
});




}
/// @nodoc
class __$MonthlyCashFlowCopyWithImpl<$Res>
    implements _$MonthlyCashFlowCopyWith<$Res> {
  __$MonthlyCashFlowCopyWithImpl(this._self, this._then);

  final _MonthlyCashFlow _self;
  final $Res Function(_MonthlyCashFlow) _then;

/// Create a copy of MonthlyCashFlow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? incomeItems = null,Object? expenseItems = null,}) {
  return _then(_MonthlyCashFlow(
incomeItems: null == incomeItems ? _self._incomeItems : incomeItems // ignore: cast_nullable_to_non_nullable
as List<MonthlyCashItem>,expenseItems: null == expenseItems ? _self._expenseItems : expenseItems // ignore: cast_nullable_to_non_nullable
as List<MonthlyCashItem>,
  ));
}


}


/// @nodoc
mixin _$MonthlyCashItem {

@JsonKey(defaultValue: '') String get categoryLabel;@JsonKey(defaultValue: '') String get sourceTypeLabel; num get amount; int get count;
/// Create a copy of MonthlyCashItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyCashItemCopyWith<MonthlyCashItem> get copyWith => _$MonthlyCashItemCopyWithImpl<MonthlyCashItem>(this as MonthlyCashItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyCashItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyCashItem&&(identical(other.categoryLabel, _this.categoryLabel) || other.categoryLabel == _this.categoryLabel)&&(identical(other.sourceTypeLabel, _this.sourceTypeLabel) || other.sourceTypeLabel == _this.sourceTypeLabel)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyCashItem;
  return Object.hash(runtimeType,_this.categoryLabel,_this.sourceTypeLabel,_this.amount,_this.count);
}

@override
String toString() {
  final _this = this as MonthlyCashItem;
  return 'MonthlyCashItem(categoryLabel: ${_this.categoryLabel}, sourceTypeLabel: ${_this.sourceTypeLabel}, amount: ${_this.amount}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $MonthlyCashItemCopyWith<$Res>  {
  factory $MonthlyCashItemCopyWith(MonthlyCashItem value, $Res Function(MonthlyCashItem) _then) = _$MonthlyCashItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String categoryLabel,@JsonKey(defaultValue: '') String sourceTypeLabel, num amount, int count
});




}
/// @nodoc
class _$MonthlyCashItemCopyWithImpl<$Res>
    implements $MonthlyCashItemCopyWith<$Res> {
  _$MonthlyCashItemCopyWithImpl(this._self, this._then);

  final MonthlyCashItem _self;
  final $Res Function(MonthlyCashItem) _then;

/// Create a copy of MonthlyCashItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categoryLabel = null,Object? sourceTypeLabel = null,Object? amount = null,Object? count = null,}) {
  return _then(MonthlyCashItem(
categoryLabel: null == categoryLabel ? _self.categoryLabel : categoryLabel // ignore: cast_nullable_to_non_nullable
as String,sourceTypeLabel: null == sourceTypeLabel ? _self.sourceTypeLabel : sourceTypeLabel // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyCashItem].
extension MonthlyCashItemPatterns on MonthlyCashItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyCashItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyCashItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyCashItem value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyCashItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyCashItem value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyCashItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String categoryLabel, @JsonKey(defaultValue: '')  String sourceTypeLabel,  num amount,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyCashItem() when $default != null:
return $default(_that.categoryLabel,_that.sourceTypeLabel,_that.amount,_that.count);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String categoryLabel, @JsonKey(defaultValue: '')  String sourceTypeLabel,  num amount,  int count)  $default,) {final _that = this;
switch (_that) {
case _MonthlyCashItem():
return $default(_that.categoryLabel,_that.sourceTypeLabel,_that.amount,_that.count);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String categoryLabel, @JsonKey(defaultValue: '')  String sourceTypeLabel,  num amount,  int count)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyCashItem() when $default != null:
return $default(_that.categoryLabel,_that.sourceTypeLabel,_that.amount,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyCashItem implements MonthlyCashItem {
  const _MonthlyCashItem({@JsonKey(defaultValue: '') required this.categoryLabel, @JsonKey(defaultValue: '') required this.sourceTypeLabel, this.amount = 0, this.count = 0});
  factory _MonthlyCashItem.fromJson(Map<String, dynamic> json) => _$MonthlyCashItemFromJson(json);

@override@JsonKey(defaultValue: '') final  String categoryLabel;
@override@JsonKey(defaultValue: '') final  String sourceTypeLabel;
@override@JsonKey() final  num amount;
@override@JsonKey() final  int count;

/// Create a copy of MonthlyCashItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyCashItemCopyWith<_MonthlyCashItem> get copyWith => __$MonthlyCashItemCopyWithImpl<_MonthlyCashItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyCashItem&&(identical(other.categoryLabel, categoryLabel) || other.categoryLabel == categoryLabel)&&(identical(other.sourceTypeLabel, sourceTypeLabel) || other.sourceTypeLabel == sourceTypeLabel)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,categoryLabel,sourceTypeLabel,amount,count);
}

@override
String toString() {
    return 'MonthlyCashItem(categoryLabel: $categoryLabel, sourceTypeLabel: $sourceTypeLabel, amount: $amount, count: $count)';
}


}

/// @nodoc
abstract mixin class _$MonthlyCashItemCopyWith<$Res> implements $MonthlyCashItemCopyWith<$Res> {
  factory _$MonthlyCashItemCopyWith(_MonthlyCashItem value, $Res Function(_MonthlyCashItem) _then) = __$MonthlyCashItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String categoryLabel,@JsonKey(defaultValue: '') String sourceTypeLabel, num amount, int count
});




}
/// @nodoc
class __$MonthlyCashItemCopyWithImpl<$Res>
    implements _$MonthlyCashItemCopyWith<$Res> {
  __$MonthlyCashItemCopyWithImpl(this._self, this._then);

  final _MonthlyCashItem _self;
  final $Res Function(_MonthlyCashItem) _then;

/// Create a copy of MonthlyCashItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categoryLabel = null,Object? sourceTypeLabel = null,Object? amount = null,Object? count = null,}) {
  return _then(_MonthlyCashItem(
categoryLabel: null == categoryLabel ? _self.categoryLabel : categoryLabel // ignore: cast_nullable_to_non_nullable
as String,sourceTypeLabel: null == sourceTypeLabel ? _self.sourceTypeLabel : sourceTypeLabel // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MonthlyTuition {

 num get currentMonthDebt; num get oldDebt; int get paidCyclesCount; int get unpaidCyclesCount;
/// Create a copy of MonthlyTuition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyTuitionCopyWith<MonthlyTuition> get copyWith => _$MonthlyTuitionCopyWithImpl<MonthlyTuition>(this as MonthlyTuition, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyTuition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyTuition&&(identical(other.currentMonthDebt, _this.currentMonthDebt) || other.currentMonthDebt == _this.currentMonthDebt)&&(identical(other.oldDebt, _this.oldDebt) || other.oldDebt == _this.oldDebt)&&(identical(other.paidCyclesCount, _this.paidCyclesCount) || other.paidCyclesCount == _this.paidCyclesCount)&&(identical(other.unpaidCyclesCount, _this.unpaidCyclesCount) || other.unpaidCyclesCount == _this.unpaidCyclesCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyTuition;
  return Object.hash(runtimeType,_this.currentMonthDebt,_this.oldDebt,_this.paidCyclesCount,_this.unpaidCyclesCount);
}

@override
String toString() {
  final _this = this as MonthlyTuition;
  return 'MonthlyTuition(currentMonthDebt: ${_this.currentMonthDebt}, oldDebt: ${_this.oldDebt}, paidCyclesCount: ${_this.paidCyclesCount}, unpaidCyclesCount: ${_this.unpaidCyclesCount})';
}


}

/// @nodoc
abstract mixin class $MonthlyTuitionCopyWith<$Res>  {
  factory $MonthlyTuitionCopyWith(MonthlyTuition value, $Res Function(MonthlyTuition) _then) = _$MonthlyTuitionCopyWithImpl;
@useResult
$Res call({
 num currentMonthDebt, num oldDebt, int paidCyclesCount, int unpaidCyclesCount
});




}
/// @nodoc
class _$MonthlyTuitionCopyWithImpl<$Res>
    implements $MonthlyTuitionCopyWith<$Res> {
  _$MonthlyTuitionCopyWithImpl(this._self, this._then);

  final MonthlyTuition _self;
  final $Res Function(MonthlyTuition) _then;

/// Create a copy of MonthlyTuition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentMonthDebt = null,Object? oldDebt = null,Object? paidCyclesCount = null,Object? unpaidCyclesCount = null,}) {
  return _then(MonthlyTuition(
currentMonthDebt: null == currentMonthDebt ? _self.currentMonthDebt : currentMonthDebt // ignore: cast_nullable_to_non_nullable
as num,oldDebt: null == oldDebt ? _self.oldDebt : oldDebt // ignore: cast_nullable_to_non_nullable
as num,paidCyclesCount: null == paidCyclesCount ? _self.paidCyclesCount : paidCyclesCount // ignore: cast_nullable_to_non_nullable
as int,unpaidCyclesCount: null == unpaidCyclesCount ? _self.unpaidCyclesCount : unpaidCyclesCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyTuition].
extension MonthlyTuitionPatterns on MonthlyTuition {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyTuition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyTuition() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyTuition value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyTuition():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyTuition value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyTuition() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num currentMonthDebt,  num oldDebt,  int paidCyclesCount,  int unpaidCyclesCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyTuition() when $default != null:
return $default(_that.currentMonthDebt,_that.oldDebt,_that.paidCyclesCount,_that.unpaidCyclesCount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num currentMonthDebt,  num oldDebt,  int paidCyclesCount,  int unpaidCyclesCount)  $default,) {final _that = this;
switch (_that) {
case _MonthlyTuition():
return $default(_that.currentMonthDebt,_that.oldDebt,_that.paidCyclesCount,_that.unpaidCyclesCount);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num currentMonthDebt,  num oldDebt,  int paidCyclesCount,  int unpaidCyclesCount)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyTuition() when $default != null:
return $default(_that.currentMonthDebt,_that.oldDebt,_that.paidCyclesCount,_that.unpaidCyclesCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyTuition implements MonthlyTuition {
  const _MonthlyTuition({this.currentMonthDebt = 0, this.oldDebt = 0, this.paidCyclesCount = 0, this.unpaidCyclesCount = 0});
  factory _MonthlyTuition.fromJson(Map<String, dynamic> json) => _$MonthlyTuitionFromJson(json);

@override@JsonKey() final  num currentMonthDebt;
@override@JsonKey() final  num oldDebt;
@override@JsonKey() final  int paidCyclesCount;
@override@JsonKey() final  int unpaidCyclesCount;

/// Create a copy of MonthlyTuition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyTuitionCopyWith<_MonthlyTuition> get copyWith => __$MonthlyTuitionCopyWithImpl<_MonthlyTuition>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyTuition&&(identical(other.currentMonthDebt, currentMonthDebt) || other.currentMonthDebt == currentMonthDebt)&&(identical(other.oldDebt, oldDebt) || other.oldDebt == oldDebt)&&(identical(other.paidCyclesCount, paidCyclesCount) || other.paidCyclesCount == paidCyclesCount)&&(identical(other.unpaidCyclesCount, unpaidCyclesCount) || other.unpaidCyclesCount == unpaidCyclesCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentMonthDebt,oldDebt,paidCyclesCount,unpaidCyclesCount);
}

@override
String toString() {
    return 'MonthlyTuition(currentMonthDebt: $currentMonthDebt, oldDebt: $oldDebt, paidCyclesCount: $paidCyclesCount, unpaidCyclesCount: $unpaidCyclesCount)';
}


}

/// @nodoc
abstract mixin class _$MonthlyTuitionCopyWith<$Res> implements $MonthlyTuitionCopyWith<$Res> {
  factory _$MonthlyTuitionCopyWith(_MonthlyTuition value, $Res Function(_MonthlyTuition) _then) = __$MonthlyTuitionCopyWithImpl;
@override @useResult
$Res call({
 num currentMonthDebt, num oldDebt, int paidCyclesCount, int unpaidCyclesCount
});




}
/// @nodoc
class __$MonthlyTuitionCopyWithImpl<$Res>
    implements _$MonthlyTuitionCopyWith<$Res> {
  __$MonthlyTuitionCopyWithImpl(this._self, this._then);

  final _MonthlyTuition _self;
  final $Res Function(_MonthlyTuition) _then;

/// Create a copy of MonthlyTuition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentMonthDebt = null,Object? oldDebt = null,Object? paidCyclesCount = null,Object? unpaidCyclesCount = null,}) {
  return _then(_MonthlyTuition(
currentMonthDebt: null == currentMonthDebt ? _self.currentMonthDebt : currentMonthDebt // ignore: cast_nullable_to_non_nullable
as num,oldDebt: null == oldDebt ? _self.oldDebt : oldDebt // ignore: cast_nullable_to_non_nullable
as num,paidCyclesCount: null == paidCyclesCount ? _self.paidCyclesCount : paidCyclesCount // ignore: cast_nullable_to_non_nullable
as int,unpaidCyclesCount: null == unpaidCyclesCount ? _self.unpaidCyclesCount : unpaidCyclesCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MonthlyWallet {

 num get topUps; num get monthlyCharges; num get withdrawals; num get adjustments; num get openingWalletBalance; num get closingWalletBalance;
/// Create a copy of MonthlyWallet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyWalletCopyWith<MonthlyWallet> get copyWith => _$MonthlyWalletCopyWithImpl<MonthlyWallet>(this as MonthlyWallet, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyWallet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyWallet&&(identical(other.topUps, _this.topUps) || other.topUps == _this.topUps)&&(identical(other.monthlyCharges, _this.monthlyCharges) || other.monthlyCharges == _this.monthlyCharges)&&(identical(other.withdrawals, _this.withdrawals) || other.withdrawals == _this.withdrawals)&&(identical(other.adjustments, _this.adjustments) || other.adjustments == _this.adjustments)&&(identical(other.openingWalletBalance, _this.openingWalletBalance) || other.openingWalletBalance == _this.openingWalletBalance)&&(identical(other.closingWalletBalance, _this.closingWalletBalance) || other.closingWalletBalance == _this.closingWalletBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyWallet;
  return Object.hash(runtimeType,_this.topUps,_this.monthlyCharges,_this.withdrawals,_this.adjustments,_this.openingWalletBalance,_this.closingWalletBalance);
}

@override
String toString() {
  final _this = this as MonthlyWallet;
  return 'MonthlyWallet(topUps: ${_this.topUps}, monthlyCharges: ${_this.monthlyCharges}, withdrawals: ${_this.withdrawals}, adjustments: ${_this.adjustments}, openingWalletBalance: ${_this.openingWalletBalance}, closingWalletBalance: ${_this.closingWalletBalance})';
}


}

/// @nodoc
abstract mixin class $MonthlyWalletCopyWith<$Res>  {
  factory $MonthlyWalletCopyWith(MonthlyWallet value, $Res Function(MonthlyWallet) _then) = _$MonthlyWalletCopyWithImpl;
@useResult
$Res call({
 num topUps, num monthlyCharges, num withdrawals, num adjustments, num openingWalletBalance, num closingWalletBalance
});




}
/// @nodoc
class _$MonthlyWalletCopyWithImpl<$Res>
    implements $MonthlyWalletCopyWith<$Res> {
  _$MonthlyWalletCopyWithImpl(this._self, this._then);

  final MonthlyWallet _self;
  final $Res Function(MonthlyWallet) _then;

/// Create a copy of MonthlyWallet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? topUps = null,Object? monthlyCharges = null,Object? withdrawals = null,Object? adjustments = null,Object? openingWalletBalance = null,Object? closingWalletBalance = null,}) {
  return _then(MonthlyWallet(
topUps: null == topUps ? _self.topUps : topUps // ignore: cast_nullable_to_non_nullable
as num,monthlyCharges: null == monthlyCharges ? _self.monthlyCharges : monthlyCharges // ignore: cast_nullable_to_non_nullable
as num,withdrawals: null == withdrawals ? _self.withdrawals : withdrawals // ignore: cast_nullable_to_non_nullable
as num,adjustments: null == adjustments ? _self.adjustments : adjustments // ignore: cast_nullable_to_non_nullable
as num,openingWalletBalance: null == openingWalletBalance ? _self.openingWalletBalance : openingWalletBalance // ignore: cast_nullable_to_non_nullable
as num,closingWalletBalance: null == closingWalletBalance ? _self.closingWalletBalance : closingWalletBalance // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyWallet].
extension MonthlyWalletPatterns on MonthlyWallet {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyWallet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyWallet() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyWallet value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyWallet():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyWallet value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyWallet() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num topUps,  num monthlyCharges,  num withdrawals,  num adjustments,  num openingWalletBalance,  num closingWalletBalance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyWallet() when $default != null:
return $default(_that.topUps,_that.monthlyCharges,_that.withdrawals,_that.adjustments,_that.openingWalletBalance,_that.closingWalletBalance);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num topUps,  num monthlyCharges,  num withdrawals,  num adjustments,  num openingWalletBalance,  num closingWalletBalance)  $default,) {final _that = this;
switch (_that) {
case _MonthlyWallet():
return $default(_that.topUps,_that.monthlyCharges,_that.withdrawals,_that.adjustments,_that.openingWalletBalance,_that.closingWalletBalance);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num topUps,  num monthlyCharges,  num withdrawals,  num adjustments,  num openingWalletBalance,  num closingWalletBalance)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyWallet() when $default != null:
return $default(_that.topUps,_that.monthlyCharges,_that.withdrawals,_that.adjustments,_that.openingWalletBalance,_that.closingWalletBalance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyWallet implements MonthlyWallet {
  const _MonthlyWallet({this.topUps = 0, this.monthlyCharges = 0, this.withdrawals = 0, this.adjustments = 0, this.openingWalletBalance = 0, this.closingWalletBalance = 0});
  factory _MonthlyWallet.fromJson(Map<String, dynamic> json) => _$MonthlyWalletFromJson(json);

@override@JsonKey() final  num topUps;
@override@JsonKey() final  num monthlyCharges;
@override@JsonKey() final  num withdrawals;
@override@JsonKey() final  num adjustments;
@override@JsonKey() final  num openingWalletBalance;
@override@JsonKey() final  num closingWalletBalance;

/// Create a copy of MonthlyWallet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyWalletCopyWith<_MonthlyWallet> get copyWith => __$MonthlyWalletCopyWithImpl<_MonthlyWallet>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyWallet&&(identical(other.topUps, topUps) || other.topUps == topUps)&&(identical(other.monthlyCharges, monthlyCharges) || other.monthlyCharges == monthlyCharges)&&(identical(other.withdrawals, withdrawals) || other.withdrawals == withdrawals)&&(identical(other.adjustments, adjustments) || other.adjustments == adjustments)&&(identical(other.openingWalletBalance, openingWalletBalance) || other.openingWalletBalance == openingWalletBalance)&&(identical(other.closingWalletBalance, closingWalletBalance) || other.closingWalletBalance == closingWalletBalance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,topUps,monthlyCharges,withdrawals,adjustments,openingWalletBalance,closingWalletBalance);
}

@override
String toString() {
    return 'MonthlyWallet(topUps: $topUps, monthlyCharges: $monthlyCharges, withdrawals: $withdrawals, adjustments: $adjustments, openingWalletBalance: $openingWalletBalance, closingWalletBalance: $closingWalletBalance)';
}


}

/// @nodoc
abstract mixin class _$MonthlyWalletCopyWith<$Res> implements $MonthlyWalletCopyWith<$Res> {
  factory _$MonthlyWalletCopyWith(_MonthlyWallet value, $Res Function(_MonthlyWallet) _then) = __$MonthlyWalletCopyWithImpl;
@override @useResult
$Res call({
 num topUps, num monthlyCharges, num withdrawals, num adjustments, num openingWalletBalance, num closingWalletBalance
});




}
/// @nodoc
class __$MonthlyWalletCopyWithImpl<$Res>
    implements _$MonthlyWalletCopyWith<$Res> {
  __$MonthlyWalletCopyWithImpl(this._self, this._then);

  final _MonthlyWallet _self;
  final $Res Function(_MonthlyWallet) _then;

/// Create a copy of MonthlyWallet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? topUps = null,Object? monthlyCharges = null,Object? withdrawals = null,Object? adjustments = null,Object? openingWalletBalance = null,Object? closingWalletBalance = null,}) {
  return _then(_MonthlyWallet(
topUps: null == topUps ? _self.topUps : topUps // ignore: cast_nullable_to_non_nullable
as num,monthlyCharges: null == monthlyCharges ? _self.monthlyCharges : monthlyCharges // ignore: cast_nullable_to_non_nullable
as num,withdrawals: null == withdrawals ? _self.withdrawals : withdrawals // ignore: cast_nullable_to_non_nullable
as num,adjustments: null == adjustments ? _self.adjustments : adjustments // ignore: cast_nullable_to_non_nullable
as num,openingWalletBalance: null == openingWalletBalance ? _self.openingWalletBalance : openingWalletBalance // ignore: cast_nullable_to_non_nullable
as num,closingWalletBalance: null == closingWalletBalance ? _self.closingWalletBalance : closingWalletBalance // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$MonthlyDebtors {

 int get debtorsCount;
/// Create a copy of MonthlyDebtors
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyDebtorsCopyWith<MonthlyDebtors> get copyWith => _$MonthlyDebtorsCopyWithImpl<MonthlyDebtors>(this as MonthlyDebtors, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyDebtors;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyDebtors&&(identical(other.debtorsCount, _this.debtorsCount) || other.debtorsCount == _this.debtorsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyDebtors;
  return Object.hash(runtimeType,_this.debtorsCount);
}

@override
String toString() {
  final _this = this as MonthlyDebtors;
  return 'MonthlyDebtors(debtorsCount: ${_this.debtorsCount})';
}


}

/// @nodoc
abstract mixin class $MonthlyDebtorsCopyWith<$Res>  {
  factory $MonthlyDebtorsCopyWith(MonthlyDebtors value, $Res Function(MonthlyDebtors) _then) = _$MonthlyDebtorsCopyWithImpl;
@useResult
$Res call({
 int debtorsCount
});




}
/// @nodoc
class _$MonthlyDebtorsCopyWithImpl<$Res>
    implements $MonthlyDebtorsCopyWith<$Res> {
  _$MonthlyDebtorsCopyWithImpl(this._self, this._then);

  final MonthlyDebtors _self;
  final $Res Function(MonthlyDebtors) _then;

/// Create a copy of MonthlyDebtors
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? debtorsCount = null,}) {
  return _then(MonthlyDebtors(
debtorsCount: null == debtorsCount ? _self.debtorsCount : debtorsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyDebtors].
extension MonthlyDebtorsPatterns on MonthlyDebtors {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyDebtors value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyDebtors() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyDebtors value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyDebtors():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyDebtors value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyDebtors() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int debtorsCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyDebtors() when $default != null:
return $default(_that.debtorsCount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int debtorsCount)  $default,) {final _that = this;
switch (_that) {
case _MonthlyDebtors():
return $default(_that.debtorsCount);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int debtorsCount)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyDebtors() when $default != null:
return $default(_that.debtorsCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyDebtors implements MonthlyDebtors {
  const _MonthlyDebtors({this.debtorsCount = 0});
  factory _MonthlyDebtors.fromJson(Map<String, dynamic> json) => _$MonthlyDebtorsFromJson(json);

@override@JsonKey() final  int debtorsCount;

/// Create a copy of MonthlyDebtors
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyDebtorsCopyWith<_MonthlyDebtors> get copyWith => __$MonthlyDebtorsCopyWithImpl<_MonthlyDebtors>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyDebtors&&(identical(other.debtorsCount, debtorsCount) || other.debtorsCount == debtorsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,debtorsCount);
}

@override
String toString() {
    return 'MonthlyDebtors(debtorsCount: $debtorsCount)';
}


}

/// @nodoc
abstract mixin class _$MonthlyDebtorsCopyWith<$Res> implements $MonthlyDebtorsCopyWith<$Res> {
  factory _$MonthlyDebtorsCopyWith(_MonthlyDebtors value, $Res Function(_MonthlyDebtors) _then) = __$MonthlyDebtorsCopyWithImpl;
@override @useResult
$Res call({
 int debtorsCount
});




}
/// @nodoc
class __$MonthlyDebtorsCopyWithImpl<$Res>
    implements _$MonthlyDebtorsCopyWith<$Res> {
  __$MonthlyDebtorsCopyWithImpl(this._self, this._then);

  final _MonthlyDebtors _self;
  final $Res Function(_MonthlyDebtors) _then;

/// Create a copy of MonthlyDebtors
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? debtorsCount = null,}) {
  return _then(_MonthlyDebtors(
debtorsCount: null == debtorsCount ? _self.debtorsCount : debtorsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MonthlyPayroll {

 num get accruedTotal; num get paidTotal; num get pendingTotal; int get recordsCount;
/// Create a copy of MonthlyPayroll
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyPayrollCopyWith<MonthlyPayroll> get copyWith => _$MonthlyPayrollCopyWithImpl<MonthlyPayroll>(this as MonthlyPayroll, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyPayroll;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyPayroll&&(identical(other.accruedTotal, _this.accruedTotal) || other.accruedTotal == _this.accruedTotal)&&(identical(other.paidTotal, _this.paidTotal) || other.paidTotal == _this.paidTotal)&&(identical(other.pendingTotal, _this.pendingTotal) || other.pendingTotal == _this.pendingTotal)&&(identical(other.recordsCount, _this.recordsCount) || other.recordsCount == _this.recordsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyPayroll;
  return Object.hash(runtimeType,_this.accruedTotal,_this.paidTotal,_this.pendingTotal,_this.recordsCount);
}

@override
String toString() {
  final _this = this as MonthlyPayroll;
  return 'MonthlyPayroll(accruedTotal: ${_this.accruedTotal}, paidTotal: ${_this.paidTotal}, pendingTotal: ${_this.pendingTotal}, recordsCount: ${_this.recordsCount})';
}


}

/// @nodoc
abstract mixin class $MonthlyPayrollCopyWith<$Res>  {
  factory $MonthlyPayrollCopyWith(MonthlyPayroll value, $Res Function(MonthlyPayroll) _then) = _$MonthlyPayrollCopyWithImpl;
@useResult
$Res call({
 num accruedTotal, num paidTotal, num pendingTotal, int recordsCount
});




}
/// @nodoc
class _$MonthlyPayrollCopyWithImpl<$Res>
    implements $MonthlyPayrollCopyWith<$Res> {
  _$MonthlyPayrollCopyWithImpl(this._self, this._then);

  final MonthlyPayroll _self;
  final $Res Function(MonthlyPayroll) _then;

/// Create a copy of MonthlyPayroll
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accruedTotal = null,Object? paidTotal = null,Object? pendingTotal = null,Object? recordsCount = null,}) {
  return _then(MonthlyPayroll(
accruedTotal: null == accruedTotal ? _self.accruedTotal : accruedTotal // ignore: cast_nullable_to_non_nullable
as num,paidTotal: null == paidTotal ? _self.paidTotal : paidTotal // ignore: cast_nullable_to_non_nullable
as num,pendingTotal: null == pendingTotal ? _self.pendingTotal : pendingTotal // ignore: cast_nullable_to_non_nullable
as num,recordsCount: null == recordsCount ? _self.recordsCount : recordsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyPayroll].
extension MonthlyPayrollPatterns on MonthlyPayroll {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyPayroll value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyPayroll() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyPayroll value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyPayroll():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyPayroll value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyPayroll() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num accruedTotal,  num paidTotal,  num pendingTotal,  int recordsCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyPayroll() when $default != null:
return $default(_that.accruedTotal,_that.paidTotal,_that.pendingTotal,_that.recordsCount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num accruedTotal,  num paidTotal,  num pendingTotal,  int recordsCount)  $default,) {final _that = this;
switch (_that) {
case _MonthlyPayroll():
return $default(_that.accruedTotal,_that.paidTotal,_that.pendingTotal,_that.recordsCount);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num accruedTotal,  num paidTotal,  num pendingTotal,  int recordsCount)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyPayroll() when $default != null:
return $default(_that.accruedTotal,_that.paidTotal,_that.pendingTotal,_that.recordsCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyPayroll implements MonthlyPayroll {
  const _MonthlyPayroll({this.accruedTotal = 0, this.paidTotal = 0, this.pendingTotal = 0, this.recordsCount = 0});
  factory _MonthlyPayroll.fromJson(Map<String, dynamic> json) => _$MonthlyPayrollFromJson(json);

@override@JsonKey() final  num accruedTotal;
@override@JsonKey() final  num paidTotal;
@override@JsonKey() final  num pendingTotal;
@override@JsonKey() final  int recordsCount;

/// Create a copy of MonthlyPayroll
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyPayrollCopyWith<_MonthlyPayroll> get copyWith => __$MonthlyPayrollCopyWithImpl<_MonthlyPayroll>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyPayroll&&(identical(other.accruedTotal, accruedTotal) || other.accruedTotal == accruedTotal)&&(identical(other.paidTotal, paidTotal) || other.paidTotal == paidTotal)&&(identical(other.pendingTotal, pendingTotal) || other.pendingTotal == pendingTotal)&&(identical(other.recordsCount, recordsCount) || other.recordsCount == recordsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accruedTotal,paidTotal,pendingTotal,recordsCount);
}

@override
String toString() {
    return 'MonthlyPayroll(accruedTotal: $accruedTotal, paidTotal: $paidTotal, pendingTotal: $pendingTotal, recordsCount: $recordsCount)';
}


}

/// @nodoc
abstract mixin class _$MonthlyPayrollCopyWith<$Res> implements $MonthlyPayrollCopyWith<$Res> {
  factory _$MonthlyPayrollCopyWith(_MonthlyPayroll value, $Res Function(_MonthlyPayroll) _then) = __$MonthlyPayrollCopyWithImpl;
@override @useResult
$Res call({
 num accruedTotal, num paidTotal, num pendingTotal, int recordsCount
});




}
/// @nodoc
class __$MonthlyPayrollCopyWithImpl<$Res>
    implements _$MonthlyPayrollCopyWith<$Res> {
  __$MonthlyPayrollCopyWithImpl(this._self, this._then);

  final _MonthlyPayroll _self;
  final $Res Function(_MonthlyPayroll) _then;

/// Create a copy of MonthlyPayroll
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accruedTotal = null,Object? paidTotal = null,Object? pendingTotal = null,Object? recordsCount = null,}) {
  return _then(_MonthlyPayroll(
accruedTotal: null == accruedTotal ? _self.accruedTotal : accruedTotal // ignore: cast_nullable_to_non_nullable
as num,paidTotal: null == paidTotal ? _self.paidTotal : paidTotal // ignore: cast_nullable_to_non_nullable
as num,pendingTotal: null == pendingTotal ? _self.pendingTotal : pendingTotal // ignore: cast_nullable_to_non_nullable
as num,recordsCount: null == recordsCount ? _self.recordsCount : recordsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MonthlyWrittenOff {

 int get count; num get amount;
/// Create a copy of MonthlyWrittenOff
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyWrittenOffCopyWith<MonthlyWrittenOff> get copyWith => _$MonthlyWrittenOffCopyWithImpl<MonthlyWrittenOff>(this as MonthlyWrittenOff, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyWrittenOff;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyWrittenOff&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.amount, _this.amount) || other.amount == _this.amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyWrittenOff;
  return Object.hash(runtimeType,_this.count,_this.amount);
}

@override
String toString() {
  final _this = this as MonthlyWrittenOff;
  return 'MonthlyWrittenOff(count: ${_this.count}, amount: ${_this.amount})';
}


}

/// @nodoc
abstract mixin class $MonthlyWrittenOffCopyWith<$Res>  {
  factory $MonthlyWrittenOffCopyWith(MonthlyWrittenOff value, $Res Function(MonthlyWrittenOff) _then) = _$MonthlyWrittenOffCopyWithImpl;
@useResult
$Res call({
 int count, num amount
});




}
/// @nodoc
class _$MonthlyWrittenOffCopyWithImpl<$Res>
    implements $MonthlyWrittenOffCopyWith<$Res> {
  _$MonthlyWrittenOffCopyWithImpl(this._self, this._then);

  final MonthlyWrittenOff _self;
  final $Res Function(MonthlyWrittenOff) _then;

/// Create a copy of MonthlyWrittenOff
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,Object? amount = null,}) {
  return _then(MonthlyWrittenOff(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyWrittenOff].
extension MonthlyWrittenOffPatterns on MonthlyWrittenOff {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyWrittenOff value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyWrittenOff() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyWrittenOff value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyWrittenOff():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyWrittenOff value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyWrittenOff() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count,  num amount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyWrittenOff() when $default != null:
return $default(_that.count,_that.amount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count,  num amount)  $default,) {final _that = this;
switch (_that) {
case _MonthlyWrittenOff():
return $default(_that.count,_that.amount);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count,  num amount)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyWrittenOff() when $default != null:
return $default(_that.count,_that.amount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyWrittenOff implements MonthlyWrittenOff {
  const _MonthlyWrittenOff({this.count = 0, this.amount = 0});
  factory _MonthlyWrittenOff.fromJson(Map<String, dynamic> json) => _$MonthlyWrittenOffFromJson(json);

@override@JsonKey() final  int count;
@override@JsonKey() final  num amount;

/// Create a copy of MonthlyWrittenOff
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyWrittenOffCopyWith<_MonthlyWrittenOff> get copyWith => __$MonthlyWrittenOffCopyWithImpl<_MonthlyWrittenOff>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyWrittenOff&&(identical(other.count, count) || other.count == count)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,count,amount);
}

@override
String toString() {
    return 'MonthlyWrittenOff(count: $count, amount: $amount)';
}


}

/// @nodoc
abstract mixin class _$MonthlyWrittenOffCopyWith<$Res> implements $MonthlyWrittenOffCopyWith<$Res> {
  factory _$MonthlyWrittenOffCopyWith(_MonthlyWrittenOff value, $Res Function(_MonthlyWrittenOff) _then) = __$MonthlyWrittenOffCopyWithImpl;
@override @useResult
$Res call({
 int count, num amount
});




}
/// @nodoc
class __$MonthlyWrittenOffCopyWithImpl<$Res>
    implements _$MonthlyWrittenOffCopyWith<$Res> {
  __$MonthlyWrittenOffCopyWithImpl(this._self, this._then);

  final _MonthlyWrittenOff _self;
  final $Res Function(_MonthlyWrittenOff) _then;

/// Create a copy of MonthlyWrittenOff
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,Object? amount = null,}) {
  return _then(_MonthlyWrittenOff(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$MonthlyReconciliation {

@JsonKey(fromJson: MonthlyReportStatus.fromValue) MonthlyReportStatus get status;@JsonKey(readValue: objectList) List<MonthlyCheck> get checks;
/// Create a copy of MonthlyReconciliation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyReconciliationCopyWith<MonthlyReconciliation> get copyWith => _$MonthlyReconciliationCopyWithImpl<MonthlyReconciliation>(this as MonthlyReconciliation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyReconciliation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyReconciliation&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.checks, _this.checks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyReconciliation;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.checks));
}

@override
String toString() {
  final _this = this as MonthlyReconciliation;
  return 'MonthlyReconciliation(status: ${_this.status}, checks: ${_this.checks})';
}


}

/// @nodoc
abstract mixin class $MonthlyReconciliationCopyWith<$Res>  {
  factory $MonthlyReconciliationCopyWith(MonthlyReconciliation value, $Res Function(MonthlyReconciliation) _then) = _$MonthlyReconciliationCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: MonthlyReportStatus.fromValue) MonthlyReportStatus status,@JsonKey(readValue: objectList) List<MonthlyCheck> checks
});




}
/// @nodoc
class _$MonthlyReconciliationCopyWithImpl<$Res>
    implements $MonthlyReconciliationCopyWith<$Res> {
  _$MonthlyReconciliationCopyWithImpl(this._self, this._then);

  final MonthlyReconciliation _self;
  final $Res Function(MonthlyReconciliation) _then;

/// Create a copy of MonthlyReconciliation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? checks = null,}) {
  return _then(MonthlyReconciliation(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MonthlyReportStatus,checks: null == checks ? _self.checks : checks // ignore: cast_nullable_to_non_nullable
as List<MonthlyCheck>,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyReconciliation].
extension MonthlyReconciliationPatterns on MonthlyReconciliation {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyReconciliation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyReconciliation() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyReconciliation value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyReconciliation():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyReconciliation value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyReconciliation() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: MonthlyReportStatus.fromValue)  MonthlyReportStatus status, @JsonKey(readValue: objectList)  List<MonthlyCheck> checks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyReconciliation() when $default != null:
return $default(_that.status,_that.checks);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: MonthlyReportStatus.fromValue)  MonthlyReportStatus status, @JsonKey(readValue: objectList)  List<MonthlyCheck> checks)  $default,) {final _that = this;
switch (_that) {
case _MonthlyReconciliation():
return $default(_that.status,_that.checks);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: MonthlyReportStatus.fromValue)  MonthlyReportStatus status, @JsonKey(readValue: objectList)  List<MonthlyCheck> checks)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyReconciliation() when $default != null:
return $default(_that.status,_that.checks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyReconciliation implements MonthlyReconciliation {
  const _MonthlyReconciliation({@JsonKey(fromJson: MonthlyReportStatus.fromValue) this.status = MonthlyReportStatus.ok, @JsonKey(readValue: objectList)  List<MonthlyCheck> checks = const <MonthlyCheck>[]}): _checks = checks;
  factory _MonthlyReconciliation.fromJson(Map<String, dynamic> json) => _$MonthlyReconciliationFromJson(json);

@override@JsonKey(fromJson: MonthlyReportStatus.fromValue) final  MonthlyReportStatus status;
 final  List<MonthlyCheck> _checks;
@override@JsonKey(readValue: objectList) List<MonthlyCheck> get checks {
  if (_checks is EqualUnmodifiableListView) return _checks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_checks);
}


/// Create a copy of MonthlyReconciliation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyReconciliationCopyWith<_MonthlyReconciliation> get copyWith => __$MonthlyReconciliationCopyWithImpl<_MonthlyReconciliation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyReconciliation&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.checks, _checks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_checks));
}

@override
String toString() {
    return 'MonthlyReconciliation(status: $status, checks: $checks)';
}


}

/// @nodoc
abstract mixin class _$MonthlyReconciliationCopyWith<$Res> implements $MonthlyReconciliationCopyWith<$Res> {
  factory _$MonthlyReconciliationCopyWith(_MonthlyReconciliation value, $Res Function(_MonthlyReconciliation) _then) = __$MonthlyReconciliationCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: MonthlyReportStatus.fromValue) MonthlyReportStatus status,@JsonKey(readValue: objectList) List<MonthlyCheck> checks
});




}
/// @nodoc
class __$MonthlyReconciliationCopyWithImpl<$Res>
    implements _$MonthlyReconciliationCopyWith<$Res> {
  __$MonthlyReconciliationCopyWithImpl(this._self, this._then);

  final _MonthlyReconciliation _self;
  final $Res Function(_MonthlyReconciliation) _then;

/// Create a copy of MonthlyReconciliation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? checks = null,}) {
  return _then(_MonthlyReconciliation(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MonthlyReportStatus,checks: null == checks ? _self._checks : checks // ignore: cast_nullable_to_non_nullable
as List<MonthlyCheck>,
  ));
}


}


/// @nodoc
mixin _$MonthlyCheck {

@JsonKey(defaultValue: '') String get keyLabel;/// 0 fine, 2 warning, 3 critical.
 int get severity; int get count; num? get amount;
/// Create a copy of MonthlyCheck
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyCheckCopyWith<MonthlyCheck> get copyWith => _$MonthlyCheckCopyWithImpl<MonthlyCheck>(this as MonthlyCheck, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthlyCheck;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyCheck&&(identical(other.keyLabel, _this.keyLabel) || other.keyLabel == _this.keyLabel)&&(identical(other.severity, _this.severity) || other.severity == _this.severity)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.amount, _this.amount) || other.amount == _this.amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MonthlyCheck;
  return Object.hash(runtimeType,_this.keyLabel,_this.severity,_this.count,_this.amount);
}

@override
String toString() {
  final _this = this as MonthlyCheck;
  return 'MonthlyCheck(keyLabel: ${_this.keyLabel}, severity: ${_this.severity}, count: ${_this.count}, amount: ${_this.amount})';
}


}

/// @nodoc
abstract mixin class $MonthlyCheckCopyWith<$Res>  {
  factory $MonthlyCheckCopyWith(MonthlyCheck value, $Res Function(MonthlyCheck) _then) = _$MonthlyCheckCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: '') String keyLabel, int severity, int count, num? amount
});




}
/// @nodoc
class _$MonthlyCheckCopyWithImpl<$Res>
    implements $MonthlyCheckCopyWith<$Res> {
  _$MonthlyCheckCopyWithImpl(this._self, this._then);

  final MonthlyCheck _self;
  final $Res Function(MonthlyCheck) _then;

/// Create a copy of MonthlyCheck
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? keyLabel = null,Object? severity = null,Object? count = null,Object? amount = freezed,}) {
  return _then(MonthlyCheck(
keyLabel: null == keyLabel ? _self.keyLabel : keyLabel // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyCheck].
extension MonthlyCheckPatterns on MonthlyCheck {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyCheck value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyCheck() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyCheck value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyCheck():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyCheck value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyCheck() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String keyLabel,  int severity,  int count,  num? amount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyCheck() when $default != null:
return $default(_that.keyLabel,_that.severity,_that.count,_that.amount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: '')  String keyLabel,  int severity,  int count,  num? amount)  $default,) {final _that = this;
switch (_that) {
case _MonthlyCheck():
return $default(_that.keyLabel,_that.severity,_that.count,_that.amount);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: '')  String keyLabel,  int severity,  int count,  num? amount)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyCheck() when $default != null:
return $default(_that.keyLabel,_that.severity,_that.count,_that.amount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MonthlyCheck extends MonthlyCheck {
  const _MonthlyCheck({@JsonKey(defaultValue: '') required this.keyLabel, this.severity = 0, this.count = 0, this.amount}): super._();
  factory _MonthlyCheck.fromJson(Map<String, dynamic> json) => _$MonthlyCheckFromJson(json);

@override@JsonKey(defaultValue: '') final  String keyLabel;
/// 0 fine, 2 warning, 3 critical.
@override@JsonKey() final  int severity;
@override@JsonKey() final  int count;
@override final  num? amount;

/// Create a copy of MonthlyCheck
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyCheckCopyWith<_MonthlyCheck> get copyWith => __$MonthlyCheckCopyWithImpl<_MonthlyCheck>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyCheck&&(identical(other.keyLabel, keyLabel) || other.keyLabel == keyLabel)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.count, count) || other.count == count)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,keyLabel,severity,count,amount);
}

@override
String toString() {
    return 'MonthlyCheck(keyLabel: $keyLabel, severity: $severity, count: $count, amount: $amount)';
}


}

/// @nodoc
abstract mixin class _$MonthlyCheckCopyWith<$Res> implements $MonthlyCheckCopyWith<$Res> {
  factory _$MonthlyCheckCopyWith(_MonthlyCheck value, $Res Function(_MonthlyCheck) _then) = __$MonthlyCheckCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: '') String keyLabel, int severity, int count, num? amount
});




}
/// @nodoc
class __$MonthlyCheckCopyWithImpl<$Res>
    implements _$MonthlyCheckCopyWith<$Res> {
  __$MonthlyCheckCopyWithImpl(this._self, this._then);

  final _MonthlyCheck _self;
  final $Res Function(_MonthlyCheck) _then;

/// Create a copy of MonthlyCheck
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? keyLabel = null,Object? severity = null,Object? count = null,Object? amount = freezed,}) {
  return _then(_MonthlyCheck(
keyLabel: null == keyLabel ? _self.keyLabel : keyLabel // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
