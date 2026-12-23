// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_month_sums.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollMonthSums {

@JsonKey(name: 'totalGrossAmount') num get gross;@JsonKey(name: 'totalBonusAmount') num get bonuses;@JsonKey(name: 'totalFineAmount') num get fines;@JsonKey(name: 'totalAdvanceDeduction') num get advances;@JsonKey(name: 'totalNetAmount') num get net;@JsonKey(name: 'totalRoundedNetAmount') num? get roundedNet;
/// Create a copy of PayrollMonthSums
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollMonthSumsCopyWith<PayrollMonthSums> get copyWith => _$PayrollMonthSumsCopyWithImpl<PayrollMonthSums>(this as PayrollMonthSums, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollMonthSums;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollMonthSums&&(identical(other.gross, _this.gross) || other.gross == _this.gross)&&(identical(other.bonuses, _this.bonuses) || other.bonuses == _this.bonuses)&&(identical(other.fines, _this.fines) || other.fines == _this.fines)&&(identical(other.advances, _this.advances) || other.advances == _this.advances)&&(identical(other.net, _this.net) || other.net == _this.net)&&(identical(other.roundedNet, _this.roundedNet) || other.roundedNet == _this.roundedNet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollMonthSums;
  return Object.hash(runtimeType,_this.gross,_this.bonuses,_this.fines,_this.advances,_this.net,_this.roundedNet);
}

@override
String toString() {
  final _this = this as PayrollMonthSums;
  return 'PayrollMonthSums(gross: ${_this.gross}, bonuses: ${_this.bonuses}, fines: ${_this.fines}, advances: ${_this.advances}, net: ${_this.net}, roundedNet: ${_this.roundedNet})';
}


}

/// @nodoc
abstract mixin class $PayrollMonthSumsCopyWith<$Res>  {
  factory $PayrollMonthSumsCopyWith(PayrollMonthSums value, $Res Function(PayrollMonthSums) _then) = _$PayrollMonthSumsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'totalGrossAmount') num gross,@JsonKey(name: 'totalBonusAmount') num bonuses,@JsonKey(name: 'totalFineAmount') num fines,@JsonKey(name: 'totalAdvanceDeduction') num advances,@JsonKey(name: 'totalNetAmount') num net,@JsonKey(name: 'totalRoundedNetAmount') num? roundedNet
});




}
/// @nodoc
class _$PayrollMonthSumsCopyWithImpl<$Res>
    implements $PayrollMonthSumsCopyWith<$Res> {
  _$PayrollMonthSumsCopyWithImpl(this._self, this._then);

  final PayrollMonthSums _self;
  final $Res Function(PayrollMonthSums) _then;

/// Create a copy of PayrollMonthSums
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gross = null,Object? bonuses = null,Object? fines = null,Object? advances = null,Object? net = null,Object? roundedNet = freezed,}) {
  return _then(PayrollMonthSums(
gross: null == gross ? _self.gross : gross // ignore: cast_nullable_to_non_nullable
as num,bonuses: null == bonuses ? _self.bonuses : bonuses // ignore: cast_nullable_to_non_nullable
as num,fines: null == fines ? _self.fines : fines // ignore: cast_nullable_to_non_nullable
as num,advances: null == advances ? _self.advances : advances // ignore: cast_nullable_to_non_nullable
as num,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as num,roundedNet: freezed == roundedNet ? _self.roundedNet : roundedNet // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollMonthSums].
extension PayrollMonthSumsPatterns on PayrollMonthSums {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollMonthSums value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollMonthSums() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollMonthSums value)  $default,){
final _that = this;
switch (_that) {
case _PayrollMonthSums():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollMonthSums value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollMonthSums() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'totalGrossAmount')  num gross, @JsonKey(name: 'totalBonusAmount')  num bonuses, @JsonKey(name: 'totalFineAmount')  num fines, @JsonKey(name: 'totalAdvanceDeduction')  num advances, @JsonKey(name: 'totalNetAmount')  num net, @JsonKey(name: 'totalRoundedNetAmount')  num? roundedNet)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollMonthSums() when $default != null:
return $default(_that.gross,_that.bonuses,_that.fines,_that.advances,_that.net,_that.roundedNet);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'totalGrossAmount')  num gross, @JsonKey(name: 'totalBonusAmount')  num bonuses, @JsonKey(name: 'totalFineAmount')  num fines, @JsonKey(name: 'totalAdvanceDeduction')  num advances, @JsonKey(name: 'totalNetAmount')  num net, @JsonKey(name: 'totalRoundedNetAmount')  num? roundedNet)  $default,) {final _that = this;
switch (_that) {
case _PayrollMonthSums():
return $default(_that.gross,_that.bonuses,_that.fines,_that.advances,_that.net,_that.roundedNet);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'totalGrossAmount')  num gross, @JsonKey(name: 'totalBonusAmount')  num bonuses, @JsonKey(name: 'totalFineAmount')  num fines, @JsonKey(name: 'totalAdvanceDeduction')  num advances, @JsonKey(name: 'totalNetAmount')  num net, @JsonKey(name: 'totalRoundedNetAmount')  num? roundedNet)?  $default,) {final _that = this;
switch (_that) {
case _PayrollMonthSums() when $default != null:
return $default(_that.gross,_that.bonuses,_that.fines,_that.advances,_that.net,_that.roundedNet);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollMonthSums implements PayrollMonthSums {
  const _PayrollMonthSums({@JsonKey(name: 'totalGrossAmount') this.gross = 0, @JsonKey(name: 'totalBonusAmount') this.bonuses = 0, @JsonKey(name: 'totalFineAmount') this.fines = 0, @JsonKey(name: 'totalAdvanceDeduction') this.advances = 0, @JsonKey(name: 'totalNetAmount') this.net = 0, @JsonKey(name: 'totalRoundedNetAmount') this.roundedNet});
  factory _PayrollMonthSums.fromJson(Map<String, dynamic> json) => _$PayrollMonthSumsFromJson(json);

@override@JsonKey(name: 'totalGrossAmount') final  num gross;
@override@JsonKey(name: 'totalBonusAmount') final  num bonuses;
@override@JsonKey(name: 'totalFineAmount') final  num fines;
@override@JsonKey(name: 'totalAdvanceDeduction') final  num advances;
@override@JsonKey(name: 'totalNetAmount') final  num net;
@override@JsonKey(name: 'totalRoundedNetAmount') final  num? roundedNet;

/// Create a copy of PayrollMonthSums
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollMonthSumsCopyWith<_PayrollMonthSums> get copyWith => __$PayrollMonthSumsCopyWithImpl<_PayrollMonthSums>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollMonthSums&&(identical(other.gross, gross) || other.gross == gross)&&(identical(other.bonuses, bonuses) || other.bonuses == bonuses)&&(identical(other.fines, fines) || other.fines == fines)&&(identical(other.advances, advances) || other.advances == advances)&&(identical(other.net, net) || other.net == net)&&(identical(other.roundedNet, roundedNet) || other.roundedNet == roundedNet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,gross,bonuses,fines,advances,net,roundedNet);
}

@override
String toString() {
    return 'PayrollMonthSums(gross: $gross, bonuses: $bonuses, fines: $fines, advances: $advances, net: $net, roundedNet: $roundedNet)';
}


}

/// @nodoc
abstract mixin class _$PayrollMonthSumsCopyWith<$Res> implements $PayrollMonthSumsCopyWith<$Res> {
  factory _$PayrollMonthSumsCopyWith(_PayrollMonthSums value, $Res Function(_PayrollMonthSums) _then) = __$PayrollMonthSumsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'totalGrossAmount') num gross,@JsonKey(name: 'totalBonusAmount') num bonuses,@JsonKey(name: 'totalFineAmount') num fines,@JsonKey(name: 'totalAdvanceDeduction') num advances,@JsonKey(name: 'totalNetAmount') num net,@JsonKey(name: 'totalRoundedNetAmount') num? roundedNet
});




}
/// @nodoc
class __$PayrollMonthSumsCopyWithImpl<$Res>
    implements _$PayrollMonthSumsCopyWith<$Res> {
  __$PayrollMonthSumsCopyWithImpl(this._self, this._then);

  final _PayrollMonthSums _self;
  final $Res Function(_PayrollMonthSums) _then;

/// Create a copy of PayrollMonthSums
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gross = null,Object? bonuses = null,Object? fines = null,Object? advances = null,Object? net = null,Object? roundedNet = freezed,}) {
  return _then(_PayrollMonthSums(
gross: null == gross ? _self.gross : gross // ignore: cast_nullable_to_non_nullable
as num,bonuses: null == bonuses ? _self.bonuses : bonuses // ignore: cast_nullable_to_non_nullable
as num,fines: null == fines ? _self.fines : fines // ignore: cast_nullable_to_non_nullable
as num,advances: null == advances ? _self.advances : advances // ignore: cast_nullable_to_non_nullable
as num,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as num,roundedNet: freezed == roundedNet ? _self.roundedNet : roundedNet // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
