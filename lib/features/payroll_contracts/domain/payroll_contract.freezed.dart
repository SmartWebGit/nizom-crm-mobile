// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_contract.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PayrollComponent {

 PayrollComponentKind get kind; double get rate;/// Only a salary: pay by the days worked and not the full amount.
 bool get fixedByWorkedDays;
/// Create a copy of PayrollComponent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollComponentCopyWith<PayrollComponent> get copyWith => _$PayrollComponentCopyWithImpl<PayrollComponent>(this as PayrollComponent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollComponent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollComponent&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.rate, _this.rate) || other.rate == _this.rate)&&(identical(other.fixedByWorkedDays, _this.fixedByWorkedDays) || other.fixedByWorkedDays == _this.fixedByWorkedDays));
}


@override
int get hashCode {
  final _this = this as PayrollComponent;
  return Object.hash(runtimeType,_this.kind,_this.rate,_this.fixedByWorkedDays);
}

@override
String toString() {
  final _this = this as PayrollComponent;
  return 'PayrollComponent(kind: ${_this.kind}, rate: ${_this.rate}, fixedByWorkedDays: ${_this.fixedByWorkedDays})';
}


}

/// @nodoc
abstract mixin class $PayrollComponentCopyWith<$Res>  {
  factory $PayrollComponentCopyWith(PayrollComponent value, $Res Function(PayrollComponent) _then) = _$PayrollComponentCopyWithImpl;
@useResult
$Res call({
 PayrollComponentKind kind, double rate, bool fixedByWorkedDays
});




}
/// @nodoc
class _$PayrollComponentCopyWithImpl<$Res>
    implements $PayrollComponentCopyWith<$Res> {
  _$PayrollComponentCopyWithImpl(this._self, this._then);

  final PayrollComponent _self;
  final $Res Function(PayrollComponent) _then;

/// Create a copy of PayrollComponent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? rate = null,Object? fixedByWorkedDays = null,}) {
  return _then(PayrollComponent(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollComponentKind,rate: null == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as double,fixedByWorkedDays: null == fixedByWorkedDays ? _self.fixedByWorkedDays : fixedByWorkedDays // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollComponent].
extension PayrollComponentPatterns on PayrollComponent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollComponent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollComponent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollComponent value)  $default,){
final _that = this;
switch (_that) {
case _PayrollComponent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollComponent value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollComponent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PayrollComponentKind kind,  double rate,  bool fixedByWorkedDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollComponent() when $default != null:
return $default(_that.kind,_that.rate,_that.fixedByWorkedDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PayrollComponentKind kind,  double rate,  bool fixedByWorkedDays)  $default,) {final _that = this;
switch (_that) {
case _PayrollComponent():
return $default(_that.kind,_that.rate,_that.fixedByWorkedDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PayrollComponentKind kind,  double rate,  bool fixedByWorkedDays)?  $default,) {final _that = this;
switch (_that) {
case _PayrollComponent() when $default != null:
return $default(_that.kind,_that.rate,_that.fixedByWorkedDays);case _:
  return null;

}
}

}

/// @nodoc


class _PayrollComponent extends PayrollComponent {
  const _PayrollComponent({required this.kind, required this.rate, this.fixedByWorkedDays = false}): super._();
  

@override final  PayrollComponentKind kind;
@override final  double rate;
/// Only a salary: pay by the days worked and not the full amount.
@override@JsonKey() final  bool fixedByWorkedDays;

/// Create a copy of PayrollComponent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollComponentCopyWith<_PayrollComponent> get copyWith => __$PayrollComponentCopyWithImpl<_PayrollComponent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollComponent&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.rate, rate) || other.rate == rate)&&(identical(other.fixedByWorkedDays, fixedByWorkedDays) || other.fixedByWorkedDays == fixedByWorkedDays));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,rate,fixedByWorkedDays);
}

@override
String toString() {
    return 'PayrollComponent(kind: $kind, rate: $rate, fixedByWorkedDays: $fixedByWorkedDays)';
}


}

/// @nodoc
abstract mixin class _$PayrollComponentCopyWith<$Res> implements $PayrollComponentCopyWith<$Res> {
  factory _$PayrollComponentCopyWith(_PayrollComponent value, $Res Function(_PayrollComponent) _then) = __$PayrollComponentCopyWithImpl;
@override @useResult
$Res call({
 PayrollComponentKind kind, double rate, bool fixedByWorkedDays
});




}
/// @nodoc
class __$PayrollComponentCopyWithImpl<$Res>
    implements _$PayrollComponentCopyWith<$Res> {
  __$PayrollComponentCopyWithImpl(this._self, this._then);

  final _PayrollComponent _self;
  final $Res Function(_PayrollComponent) _then;

/// Create a copy of PayrollComponent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? rate = null,Object? fixedByWorkedDays = null,}) {
  return _then(_PayrollComponent(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollComponentKind,rate: null == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as double,fixedByWorkedDays: null == fixedByWorkedDays ? _self.fixedByWorkedDays : fixedByWorkedDays // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PayrollContract {

@JsonKey(defaultValue: 0) int get id;@JsonKey(fromJson: parseDate) DateTime? get effectiveFrom;/// `null`: no end.
@JsonKey(fromJson: parseDate) DateTime? get effectiveTo;@JsonKey(defaultValue: false) bool get isCurrent;/// Paid or approved months lie in its period: it can no longer be changed or deleted.
@JsonKey(defaultValue: false) bool get isLocked;@JsonKey(fromJson: _readComponents) List<PayrollComponent> get components; String? get description;
/// Create a copy of PayrollContract
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollContractCopyWith<PayrollContract> get copyWith => _$PayrollContractCopyWithImpl<PayrollContract>(this as PayrollContract, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollContract;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollContract&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.effectiveFrom, _this.effectiveFrom) || other.effectiveFrom == _this.effectiveFrom)&&(identical(other.effectiveTo, _this.effectiveTo) || other.effectiveTo == _this.effectiveTo)&&(identical(other.isCurrent, _this.isCurrent) || other.isCurrent == _this.isCurrent)&&(identical(other.isLocked, _this.isLocked) || other.isLocked == _this.isLocked)&&const DeepCollectionEquality().equals(other.components, _this.components)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollContract;
  return Object.hash(runtimeType,_this.id,_this.effectiveFrom,_this.effectiveTo,_this.isCurrent,_this.isLocked,const DeepCollectionEquality().hash(_this.components),_this.description);
}

@override
String toString() {
  final _this = this as PayrollContract;
  return 'PayrollContract(id: ${_this.id}, effectiveFrom: ${_this.effectiveFrom}, effectiveTo: ${_this.effectiveTo}, isCurrent: ${_this.isCurrent}, isLocked: ${_this.isLocked}, components: ${_this.components}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $PayrollContractCopyWith<$Res>  {
  factory $PayrollContractCopyWith(PayrollContract value, $Res Function(PayrollContract) _then) = _$PayrollContractCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: parseDate) DateTime? effectiveFrom,@JsonKey(fromJson: parseDate) DateTime? effectiveTo,@JsonKey(defaultValue: false) bool isCurrent,@JsonKey(defaultValue: false) bool isLocked,@JsonKey(fromJson: _readComponents) List<PayrollComponent> components, String? description
});




}
/// @nodoc
class _$PayrollContractCopyWithImpl<$Res>
    implements $PayrollContractCopyWith<$Res> {
  _$PayrollContractCopyWithImpl(this._self, this._then);

  final PayrollContract _self;
  final $Res Function(PayrollContract) _then;

/// Create a copy of PayrollContract
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? effectiveFrom = freezed,Object? effectiveTo = freezed,Object? isCurrent = null,Object? isLocked = null,Object? components = null,Object? description = freezed,}) {
  return _then(PayrollContract(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,effectiveFrom: freezed == effectiveFrom ? _self.effectiveFrom : effectiveFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,effectiveTo: freezed == effectiveTo ? _self.effectiveTo : effectiveTo // ignore: cast_nullable_to_non_nullable
as DateTime?,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,components: null == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as List<PayrollComponent>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollContract].
extension PayrollContractPatterns on PayrollContract {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollContract value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollContract() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollContract value)  $default,){
final _that = this;
switch (_that) {
case _PayrollContract():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollContract value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollContract() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: parseDate)  DateTime? effectiveFrom, @JsonKey(fromJson: parseDate)  DateTime? effectiveTo, @JsonKey(defaultValue: false)  bool isCurrent, @JsonKey(defaultValue: false)  bool isLocked, @JsonKey(fromJson: _readComponents)  List<PayrollComponent> components,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollContract() when $default != null:
return $default(_that.id,_that.effectiveFrom,_that.effectiveTo,_that.isCurrent,_that.isLocked,_that.components,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: parseDate)  DateTime? effectiveFrom, @JsonKey(fromJson: parseDate)  DateTime? effectiveTo, @JsonKey(defaultValue: false)  bool isCurrent, @JsonKey(defaultValue: false)  bool isLocked, @JsonKey(fromJson: _readComponents)  List<PayrollComponent> components,  String? description)  $default,) {final _that = this;
switch (_that) {
case _PayrollContract():
return $default(_that.id,_that.effectiveFrom,_that.effectiveTo,_that.isCurrent,_that.isLocked,_that.components,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: parseDate)  DateTime? effectiveFrom, @JsonKey(fromJson: parseDate)  DateTime? effectiveTo, @JsonKey(defaultValue: false)  bool isCurrent, @JsonKey(defaultValue: false)  bool isLocked, @JsonKey(fromJson: _readComponents)  List<PayrollComponent> components,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _PayrollContract() when $default != null:
return $default(_that.id,_that.effectiveFrom,_that.effectiveTo,_that.isCurrent,_that.isLocked,_that.components,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollContract extends PayrollContract {
  const _PayrollContract({@JsonKey(defaultValue: 0) required this.id, @JsonKey(fromJson: parseDate) this.effectiveFrom, @JsonKey(fromJson: parseDate) this.effectiveTo, @JsonKey(defaultValue: false) required this.isCurrent, @JsonKey(defaultValue: false) required this.isLocked, @JsonKey(fromJson: _readComponents) required  List<PayrollComponent> components, this.description}): _components = components,super._();
  factory _PayrollContract.fromJson(Map<String, dynamic> json) => _$PayrollContractFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(fromJson: parseDate) final  DateTime? effectiveFrom;
/// `null`: no end.
@override@JsonKey(fromJson: parseDate) final  DateTime? effectiveTo;
@override@JsonKey(defaultValue: false) final  bool isCurrent;
/// Paid or approved months lie in its period: it can no longer be changed or deleted.
@override@JsonKey(defaultValue: false) final  bool isLocked;
 final  List<PayrollComponent> _components;
@override@JsonKey(fromJson: _readComponents) List<PayrollComponent> get components {
  if (_components is EqualUnmodifiableListView) return _components;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_components);
}

@override final  String? description;

/// Create a copy of PayrollContract
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollContractCopyWith<_PayrollContract> get copyWith => __$PayrollContractCopyWithImpl<_PayrollContract>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollContract&&(identical(other.id, id) || other.id == id)&&(identical(other.effectiveFrom, effectiveFrom) || other.effectiveFrom == effectiveFrom)&&(identical(other.effectiveTo, effectiveTo) || other.effectiveTo == effectiveTo)&&(identical(other.isCurrent, isCurrent) || other.isCurrent == isCurrent)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&const DeepCollectionEquality().equals(other.components, _components)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,effectiveFrom,effectiveTo,isCurrent,isLocked,const DeepCollectionEquality().hash(_components),description);
}

@override
String toString() {
    return 'PayrollContract(id: $id, effectiveFrom: $effectiveFrom, effectiveTo: $effectiveTo, isCurrent: $isCurrent, isLocked: $isLocked, components: $components, description: $description)';
}


}

/// @nodoc
abstract mixin class _$PayrollContractCopyWith<$Res> implements $PayrollContractCopyWith<$Res> {
  factory _$PayrollContractCopyWith(_PayrollContract value, $Res Function(_PayrollContract) _then) = __$PayrollContractCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: parseDate) DateTime? effectiveFrom,@JsonKey(fromJson: parseDate) DateTime? effectiveTo,@JsonKey(defaultValue: false) bool isCurrent,@JsonKey(defaultValue: false) bool isLocked,@JsonKey(fromJson: _readComponents) List<PayrollComponent> components, String? description
});




}
/// @nodoc
class __$PayrollContractCopyWithImpl<$Res>
    implements _$PayrollContractCopyWith<$Res> {
  __$PayrollContractCopyWithImpl(this._self, this._then);

  final _PayrollContract _self;
  final $Res Function(_PayrollContract) _then;

/// Create a copy of PayrollContract
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? effectiveFrom = freezed,Object? effectiveTo = freezed,Object? isCurrent = null,Object? isLocked = null,Object? components = null,Object? description = freezed,}) {
  return _then(_PayrollContract(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,effectiveFrom: freezed == effectiveFrom ? _self.effectiveFrom : effectiveFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,effectiveTo: freezed == effectiveTo ? _self.effectiveTo : effectiveTo // ignore: cast_nullable_to_non_nullable
as DateTime?,isCurrent: null == isCurrent ? _self.isCurrent : isCurrent // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,components: null == components ? _self._components : components // ignore: cast_nullable_to_non_nullable
as List<PayrollComponent>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
