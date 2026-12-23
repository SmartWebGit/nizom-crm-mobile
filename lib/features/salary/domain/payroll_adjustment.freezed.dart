// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_adjustment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollAdjustment {

@JsonKey(defaultValue: 0) int get id;@JsonKey(fromJson: _type) PayrollAdjustmentType get type; num get amount;@JsonKey(fromJson: nonEmptyString) String? get reason;@JsonKey(name: 'createdByUserName', fromJson: nonEmptyString) String? get createdBy;@JsonKey(fromJson: parseDate) DateTime? get createdAt;/// The cash expense of an advance: deleting the advance removes it too.
 int? get transactionId;/// `08.2026`: the month it belongs to, when not this one.
@JsonKey(fromJson: nonEmptyString) String? get sourcePeriod;/// The caption of a line of one's own.
@JsonKey(fromJson: nonEmptyString) String? get title; bool get canEdit; bool get canDelete;
/// Create a copy of PayrollAdjustment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollAdjustmentCopyWith<PayrollAdjustment> get copyWith => _$PayrollAdjustmentCopyWithImpl<PayrollAdjustment>(this as PayrollAdjustment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PayrollAdjustment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollAdjustment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.transactionId, _this.transactionId) || other.transactionId == _this.transactionId)&&(identical(other.sourcePeriod, _this.sourcePeriod) || other.sourcePeriod == _this.sourcePeriod)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.canDelete, _this.canDelete) || other.canDelete == _this.canDelete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollAdjustment;
  return Object.hash(runtimeType,_this.id,_this.type,_this.amount,_this.reason,_this.createdBy,_this.createdAt,_this.transactionId,_this.sourcePeriod,_this.title,_this.canEdit,_this.canDelete);
}

@override
String toString() {
  final _this = this as PayrollAdjustment;
  return 'PayrollAdjustment(id: ${_this.id}, type: ${_this.type}, amount: ${_this.amount}, reason: ${_this.reason}, createdBy: ${_this.createdBy}, createdAt: ${_this.createdAt}, transactionId: ${_this.transactionId}, sourcePeriod: ${_this.sourcePeriod}, title: ${_this.title}, canEdit: ${_this.canEdit}, canDelete: ${_this.canDelete})';
}


}

/// @nodoc
abstract mixin class $PayrollAdjustmentCopyWith<$Res>  {
  factory $PayrollAdjustmentCopyWith(PayrollAdjustment value, $Res Function(PayrollAdjustment) _then) = _$PayrollAdjustmentCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: _type) PayrollAdjustmentType type, num amount,@JsonKey(fromJson: nonEmptyString) String? reason,@JsonKey(name: 'createdByUserName', fromJson: nonEmptyString) String? createdBy,@JsonKey(fromJson: parseDate) DateTime? createdAt, int? transactionId,@JsonKey(fromJson: nonEmptyString) String? sourcePeriod,@JsonKey(fromJson: nonEmptyString) String? title, bool canEdit, bool canDelete
});




}
/// @nodoc
class _$PayrollAdjustmentCopyWithImpl<$Res>
    implements $PayrollAdjustmentCopyWith<$Res> {
  _$PayrollAdjustmentCopyWithImpl(this._self, this._then);

  final PayrollAdjustment _self;
  final $Res Function(PayrollAdjustment) _then;

/// Create a copy of PayrollAdjustment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? reason = freezed,Object? createdBy = freezed,Object? createdAt = freezed,Object? transactionId = freezed,Object? sourcePeriod = freezed,Object? title = freezed,Object? canEdit = null,Object? canDelete = null,}) {
  return _then(PayrollAdjustment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PayrollAdjustmentType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as int?,sourcePeriod: freezed == sourcePeriod ? _self.sourcePeriod : sourcePeriod // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canDelete: null == canDelete ? _self.canDelete : canDelete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollAdjustment].
extension PayrollAdjustmentPatterns on PayrollAdjustment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollAdjustment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollAdjustment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollAdjustment value)  $default,){
final _that = this;
switch (_that) {
case _PayrollAdjustment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollAdjustment value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollAdjustment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: _type)  PayrollAdjustmentType type,  num amount, @JsonKey(fromJson: nonEmptyString)  String? reason, @JsonKey(name: 'createdByUserName', fromJson: nonEmptyString)  String? createdBy, @JsonKey(fromJson: parseDate)  DateTime? createdAt,  int? transactionId, @JsonKey(fromJson: nonEmptyString)  String? sourcePeriod, @JsonKey(fromJson: nonEmptyString)  String? title,  bool canEdit,  bool canDelete)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollAdjustment() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.reason,_that.createdBy,_that.createdAt,_that.transactionId,_that.sourcePeriod,_that.title,_that.canEdit,_that.canDelete);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: _type)  PayrollAdjustmentType type,  num amount, @JsonKey(fromJson: nonEmptyString)  String? reason, @JsonKey(name: 'createdByUserName', fromJson: nonEmptyString)  String? createdBy, @JsonKey(fromJson: parseDate)  DateTime? createdAt,  int? transactionId, @JsonKey(fromJson: nonEmptyString)  String? sourcePeriod, @JsonKey(fromJson: nonEmptyString)  String? title,  bool canEdit,  bool canDelete)  $default,) {final _that = this;
switch (_that) {
case _PayrollAdjustment():
return $default(_that.id,_that.type,_that.amount,_that.reason,_that.createdBy,_that.createdAt,_that.transactionId,_that.sourcePeriod,_that.title,_that.canEdit,_that.canDelete);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: 0)  int id, @JsonKey(fromJson: _type)  PayrollAdjustmentType type,  num amount, @JsonKey(fromJson: nonEmptyString)  String? reason, @JsonKey(name: 'createdByUserName', fromJson: nonEmptyString)  String? createdBy, @JsonKey(fromJson: parseDate)  DateTime? createdAt,  int? transactionId, @JsonKey(fromJson: nonEmptyString)  String? sourcePeriod, @JsonKey(fromJson: nonEmptyString)  String? title,  bool canEdit,  bool canDelete)?  $default,) {final _that = this;
switch (_that) {
case _PayrollAdjustment() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.reason,_that.createdBy,_that.createdAt,_that.transactionId,_that.sourcePeriod,_that.title,_that.canEdit,_that.canDelete);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PayrollAdjustment extends PayrollAdjustment {
  const _PayrollAdjustment({@JsonKey(defaultValue: 0) required this.id, @JsonKey(fromJson: _type) required this.type, this.amount = 0, @JsonKey(fromJson: nonEmptyString) this.reason, @JsonKey(name: 'createdByUserName', fromJson: nonEmptyString) this.createdBy, @JsonKey(fromJson: parseDate) this.createdAt, this.transactionId, @JsonKey(fromJson: nonEmptyString) this.sourcePeriod, @JsonKey(fromJson: nonEmptyString) this.title, this.canEdit = false, this.canDelete = false}): super._();
  factory _PayrollAdjustment.fromJson(Map<String, dynamic> json) => _$PayrollAdjustmentFromJson(json);

@override@JsonKey(defaultValue: 0) final  int id;
@override@JsonKey(fromJson: _type) final  PayrollAdjustmentType type;
@override@JsonKey() final  num amount;
@override@JsonKey(fromJson: nonEmptyString) final  String? reason;
@override@JsonKey(name: 'createdByUserName', fromJson: nonEmptyString) final  String? createdBy;
@override@JsonKey(fromJson: parseDate) final  DateTime? createdAt;
/// The cash expense of an advance: deleting the advance removes it too.
@override final  int? transactionId;
/// `08.2026`: the month it belongs to, when not this one.
@override@JsonKey(fromJson: nonEmptyString) final  String? sourcePeriod;
/// The caption of a line of one's own.
@override@JsonKey(fromJson: nonEmptyString) final  String? title;
@override@JsonKey() final  bool canEdit;
@override@JsonKey() final  bool canDelete;

/// Create a copy of PayrollAdjustment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollAdjustmentCopyWith<_PayrollAdjustment> get copyWith => __$PayrollAdjustmentCopyWithImpl<_PayrollAdjustment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollAdjustment&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.sourcePeriod, sourcePeriod) || other.sourcePeriod == sourcePeriod)&&(identical(other.title, title) || other.title == title)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.canDelete, canDelete) || other.canDelete == canDelete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,amount,reason,createdBy,createdAt,transactionId,sourcePeriod,title,canEdit,canDelete);
}

@override
String toString() {
    return 'PayrollAdjustment(id: $id, type: $type, amount: $amount, reason: $reason, createdBy: $createdBy, createdAt: $createdAt, transactionId: $transactionId, sourcePeriod: $sourcePeriod, title: $title, canEdit: $canEdit, canDelete: $canDelete)';
}


}

/// @nodoc
abstract mixin class _$PayrollAdjustmentCopyWith<$Res> implements $PayrollAdjustmentCopyWith<$Res> {
  factory _$PayrollAdjustmentCopyWith(_PayrollAdjustment value, $Res Function(_PayrollAdjustment) _then) = __$PayrollAdjustmentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: 0) int id,@JsonKey(fromJson: _type) PayrollAdjustmentType type, num amount,@JsonKey(fromJson: nonEmptyString) String? reason,@JsonKey(name: 'createdByUserName', fromJson: nonEmptyString) String? createdBy,@JsonKey(fromJson: parseDate) DateTime? createdAt, int? transactionId,@JsonKey(fromJson: nonEmptyString) String? sourcePeriod,@JsonKey(fromJson: nonEmptyString) String? title, bool canEdit, bool canDelete
});




}
/// @nodoc
class __$PayrollAdjustmentCopyWithImpl<$Res>
    implements _$PayrollAdjustmentCopyWith<$Res> {
  __$PayrollAdjustmentCopyWithImpl(this._self, this._then);

  final _PayrollAdjustment _self;
  final $Res Function(_PayrollAdjustment) _then;

/// Create a copy of PayrollAdjustment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? reason = freezed,Object? createdBy = freezed,Object? createdAt = freezed,Object? transactionId = freezed,Object? sourcePeriod = freezed,Object? title = freezed,Object? canEdit = null,Object? canDelete = null,}) {
  return _then(_PayrollAdjustment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PayrollAdjustmentType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as int?,sourcePeriod: freezed == sourcePeriod ? _self.sourcePeriod : sourcePeriod // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canDelete: null == canDelete ? _self.canDelete : canDelete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
