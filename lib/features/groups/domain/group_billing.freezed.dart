// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_billing.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GroupBilling {

/// `null`: the payments start later than today.
@JsonKey(fromJson: parseDay) DateTime? get currentPeriodStart;/// The day the next period starts: the last day of this one is the day before.
@JsonKey(fromJson: parseDay) DateTime? get currentPeriodEnd;/// `null`: the group ends before another period.
@JsonKey(fromJson: parseDay) DateTime? get nextPaymentDate;
/// Create a copy of GroupBilling
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupBillingCopyWith<GroupBilling> get copyWith => _$GroupBillingCopyWithImpl<GroupBilling>(this as GroupBilling, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupBilling;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupBilling&&(identical(other.currentPeriodStart, _this.currentPeriodStart) || other.currentPeriodStart == _this.currentPeriodStart)&&(identical(other.currentPeriodEnd, _this.currentPeriodEnd) || other.currentPeriodEnd == _this.currentPeriodEnd)&&(identical(other.nextPaymentDate, _this.nextPaymentDate) || other.nextPaymentDate == _this.nextPaymentDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GroupBilling;
  return Object.hash(runtimeType,_this.currentPeriodStart,_this.currentPeriodEnd,_this.nextPaymentDate);
}

@override
String toString() {
  final _this = this as GroupBilling;
  return 'GroupBilling(currentPeriodStart: ${_this.currentPeriodStart}, currentPeriodEnd: ${_this.currentPeriodEnd}, nextPaymentDate: ${_this.nextPaymentDate})';
}


}

/// @nodoc
abstract mixin class $GroupBillingCopyWith<$Res>  {
  factory $GroupBillingCopyWith(GroupBilling value, $Res Function(GroupBilling) _then) = _$GroupBillingCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDay) DateTime? currentPeriodStart,@JsonKey(fromJson: parseDay) DateTime? currentPeriodEnd,@JsonKey(fromJson: parseDay) DateTime? nextPaymentDate
});




}
/// @nodoc
class _$GroupBillingCopyWithImpl<$Res>
    implements $GroupBillingCopyWith<$Res> {
  _$GroupBillingCopyWithImpl(this._self, this._then);

  final GroupBilling _self;
  final $Res Function(GroupBilling) _then;

/// Create a copy of GroupBilling
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPeriodStart = freezed,Object? currentPeriodEnd = freezed,Object? nextPaymentDate = freezed,}) {
  return _then(GroupBilling(
currentPeriodStart: freezed == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,currentPeriodEnd: freezed == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,nextPaymentDate: freezed == nextPaymentDate ? _self.nextPaymentDate : nextPaymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupBilling].
extension GroupBillingPatterns on GroupBilling {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupBilling value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupBilling() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupBilling value)  $default,){
final _that = this;
switch (_that) {
case _GroupBilling():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupBilling value)?  $default,){
final _that = this;
switch (_that) {
case _GroupBilling() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDay)  DateTime? currentPeriodStart, @JsonKey(fromJson: parseDay)  DateTime? currentPeriodEnd, @JsonKey(fromJson: parseDay)  DateTime? nextPaymentDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupBilling() when $default != null:
return $default(_that.currentPeriodStart,_that.currentPeriodEnd,_that.nextPaymentDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDay)  DateTime? currentPeriodStart, @JsonKey(fromJson: parseDay)  DateTime? currentPeriodEnd, @JsonKey(fromJson: parseDay)  DateTime? nextPaymentDate)  $default,) {final _that = this;
switch (_that) {
case _GroupBilling():
return $default(_that.currentPeriodStart,_that.currentPeriodEnd,_that.nextPaymentDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDay)  DateTime? currentPeriodStart, @JsonKey(fromJson: parseDay)  DateTime? currentPeriodEnd, @JsonKey(fromJson: parseDay)  DateTime? nextPaymentDate)?  $default,) {final _that = this;
switch (_that) {
case _GroupBilling() when $default != null:
return $default(_that.currentPeriodStart,_that.currentPeriodEnd,_that.nextPaymentDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _GroupBilling implements GroupBilling {
  const _GroupBilling({@JsonKey(fromJson: parseDay) this.currentPeriodStart, @JsonKey(fromJson: parseDay) this.currentPeriodEnd, @JsonKey(fromJson: parseDay) this.nextPaymentDate});
  factory _GroupBilling.fromJson(Map<String, dynamic> json) => _$GroupBillingFromJson(json);

/// `null`: the payments start later than today.
@override@JsonKey(fromJson: parseDay) final  DateTime? currentPeriodStart;
/// The day the next period starts: the last day of this one is the day before.
@override@JsonKey(fromJson: parseDay) final  DateTime? currentPeriodEnd;
/// `null`: the group ends before another period.
@override@JsonKey(fromJson: parseDay) final  DateTime? nextPaymentDate;

/// Create a copy of GroupBilling
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupBillingCopyWith<_GroupBilling> get copyWith => __$GroupBillingCopyWithImpl<_GroupBilling>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupBilling&&(identical(other.currentPeriodStart, currentPeriodStart) || other.currentPeriodStart == currentPeriodStart)&&(identical(other.currentPeriodEnd, currentPeriodEnd) || other.currentPeriodEnd == currentPeriodEnd)&&(identical(other.nextPaymentDate, nextPaymentDate) || other.nextPaymentDate == nextPaymentDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPeriodStart,currentPeriodEnd,nextPaymentDate);
}

@override
String toString() {
    return 'GroupBilling(currentPeriodStart: $currentPeriodStart, currentPeriodEnd: $currentPeriodEnd, nextPaymentDate: $nextPaymentDate)';
}


}

/// @nodoc
abstract mixin class _$GroupBillingCopyWith<$Res> implements $GroupBillingCopyWith<$Res> {
  factory _$GroupBillingCopyWith(_GroupBilling value, $Res Function(_GroupBilling) _then) = __$GroupBillingCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDay) DateTime? currentPeriodStart,@JsonKey(fromJson: parseDay) DateTime? currentPeriodEnd,@JsonKey(fromJson: parseDay) DateTime? nextPaymentDate
});




}
/// @nodoc
class __$GroupBillingCopyWithImpl<$Res>
    implements _$GroupBillingCopyWith<$Res> {
  __$GroupBillingCopyWithImpl(this._self, this._then);

  final _GroupBilling _self;
  final $Res Function(_GroupBilling) _then;

/// Create a copy of GroupBilling
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPeriodStart = freezed,Object? currentPeriodEnd = freezed,Object? nextPaymentDate = freezed,}) {
  return _then(_GroupBilling(
currentPeriodStart: freezed == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,currentPeriodEnd: freezed == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,nextPaymentDate: freezed == nextPaymentDate ? _self.nextPaymentDate : nextPaymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$StudentBilling {

/// `null`: nothing is charged for today.
@JsonKey(fromJson: parseDay) DateTime? get currentPeriodStart;@JsonKey(fromJson: parseDay) DateTime? get currentPeriodEnd;/// With the discount and the share of a month that is not whole.
@JsonKey(fromJson: looseNum) num? get currentAmount;@JsonKey(name: 'currentStatus', fromJson: _isPaid) bool get isPaid;/// Not paid and due by today, in this group; the wallet balance is not taken off.
@JsonKey(defaultValue: 0) num get unpaidDueAmount;@JsonKey(fromJson: parseDay) DateTime? get nextPaymentDate;
/// Create a copy of StudentBilling
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentBillingCopyWith<StudentBilling> get copyWith => _$StudentBillingCopyWithImpl<StudentBilling>(this as StudentBilling, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StudentBilling;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentBilling&&(identical(other.currentPeriodStart, _this.currentPeriodStart) || other.currentPeriodStart == _this.currentPeriodStart)&&(identical(other.currentPeriodEnd, _this.currentPeriodEnd) || other.currentPeriodEnd == _this.currentPeriodEnd)&&(identical(other.currentAmount, _this.currentAmount) || other.currentAmount == _this.currentAmount)&&(identical(other.isPaid, _this.isPaid) || other.isPaid == _this.isPaid)&&(identical(other.unpaidDueAmount, _this.unpaidDueAmount) || other.unpaidDueAmount == _this.unpaidDueAmount)&&(identical(other.nextPaymentDate, _this.nextPaymentDate) || other.nextPaymentDate == _this.nextPaymentDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudentBilling;
  return Object.hash(runtimeType,_this.currentPeriodStart,_this.currentPeriodEnd,_this.currentAmount,_this.isPaid,_this.unpaidDueAmount,_this.nextPaymentDate);
}

@override
String toString() {
  final _this = this as StudentBilling;
  return 'StudentBilling(currentPeriodStart: ${_this.currentPeriodStart}, currentPeriodEnd: ${_this.currentPeriodEnd}, currentAmount: ${_this.currentAmount}, isPaid: ${_this.isPaid}, unpaidDueAmount: ${_this.unpaidDueAmount}, nextPaymentDate: ${_this.nextPaymentDate})';
}


}

/// @nodoc
abstract mixin class $StudentBillingCopyWith<$Res>  {
  factory $StudentBillingCopyWith(StudentBilling value, $Res Function(StudentBilling) _then) = _$StudentBillingCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDay) DateTime? currentPeriodStart,@JsonKey(fromJson: parseDay) DateTime? currentPeriodEnd,@JsonKey(fromJson: looseNum) num? currentAmount,@JsonKey(name: 'currentStatus', fromJson: _isPaid) bool isPaid,@JsonKey(defaultValue: 0) num unpaidDueAmount,@JsonKey(fromJson: parseDay) DateTime? nextPaymentDate
});




}
/// @nodoc
class _$StudentBillingCopyWithImpl<$Res>
    implements $StudentBillingCopyWith<$Res> {
  _$StudentBillingCopyWithImpl(this._self, this._then);

  final StudentBilling _self;
  final $Res Function(StudentBilling) _then;

/// Create a copy of StudentBilling
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPeriodStart = freezed,Object? currentPeriodEnd = freezed,Object? currentAmount = freezed,Object? isPaid = null,Object? unpaidDueAmount = null,Object? nextPaymentDate = freezed,}) {
  return _then(StudentBilling(
currentPeriodStart: freezed == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,currentPeriodEnd: freezed == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,currentAmount: freezed == currentAmount ? _self.currentAmount : currentAmount // ignore: cast_nullable_to_non_nullable
as num?,isPaid: null == isPaid ? _self.isPaid : isPaid // ignore: cast_nullable_to_non_nullable
as bool,unpaidDueAmount: null == unpaidDueAmount ? _self.unpaidDueAmount : unpaidDueAmount // ignore: cast_nullable_to_non_nullable
as num,nextPaymentDate: freezed == nextPaymentDate ? _self.nextPaymentDate : nextPaymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentBilling].
extension StudentBillingPatterns on StudentBilling {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentBilling value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentBilling() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentBilling value)  $default,){
final _that = this;
switch (_that) {
case _StudentBilling():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentBilling value)?  $default,){
final _that = this;
switch (_that) {
case _StudentBilling() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDay)  DateTime? currentPeriodStart, @JsonKey(fromJson: parseDay)  DateTime? currentPeriodEnd, @JsonKey(fromJson: looseNum)  num? currentAmount, @JsonKey(name: 'currentStatus', fromJson: _isPaid)  bool isPaid, @JsonKey(defaultValue: 0)  num unpaidDueAmount, @JsonKey(fromJson: parseDay)  DateTime? nextPaymentDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentBilling() when $default != null:
return $default(_that.currentPeriodStart,_that.currentPeriodEnd,_that.currentAmount,_that.isPaid,_that.unpaidDueAmount,_that.nextPaymentDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDay)  DateTime? currentPeriodStart, @JsonKey(fromJson: parseDay)  DateTime? currentPeriodEnd, @JsonKey(fromJson: looseNum)  num? currentAmount, @JsonKey(name: 'currentStatus', fromJson: _isPaid)  bool isPaid, @JsonKey(defaultValue: 0)  num unpaidDueAmount, @JsonKey(fromJson: parseDay)  DateTime? nextPaymentDate)  $default,) {final _that = this;
switch (_that) {
case _StudentBilling():
return $default(_that.currentPeriodStart,_that.currentPeriodEnd,_that.currentAmount,_that.isPaid,_that.unpaidDueAmount,_that.nextPaymentDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDay)  DateTime? currentPeriodStart, @JsonKey(fromJson: parseDay)  DateTime? currentPeriodEnd, @JsonKey(fromJson: looseNum)  num? currentAmount, @JsonKey(name: 'currentStatus', fromJson: _isPaid)  bool isPaid, @JsonKey(defaultValue: 0)  num unpaidDueAmount, @JsonKey(fromJson: parseDay)  DateTime? nextPaymentDate)?  $default,) {final _that = this;
switch (_that) {
case _StudentBilling() when $default != null:
return $default(_that.currentPeriodStart,_that.currentPeriodEnd,_that.currentAmount,_that.isPaid,_that.unpaidDueAmount,_that.nextPaymentDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _StudentBilling extends StudentBilling {
  const _StudentBilling({@JsonKey(fromJson: parseDay) this.currentPeriodStart, @JsonKey(fromJson: parseDay) this.currentPeriodEnd, @JsonKey(fromJson: looseNum) this.currentAmount, @JsonKey(name: 'currentStatus', fromJson: _isPaid) required this.isPaid, @JsonKey(defaultValue: 0) required this.unpaidDueAmount, @JsonKey(fromJson: parseDay) this.nextPaymentDate}): super._();
  factory _StudentBilling.fromJson(Map<String, dynamic> json) => _$StudentBillingFromJson(json);

/// `null`: nothing is charged for today.
@override@JsonKey(fromJson: parseDay) final  DateTime? currentPeriodStart;
@override@JsonKey(fromJson: parseDay) final  DateTime? currentPeriodEnd;
/// With the discount and the share of a month that is not whole.
@override@JsonKey(fromJson: looseNum) final  num? currentAmount;
@override@JsonKey(name: 'currentStatus', fromJson: _isPaid) final  bool isPaid;
/// Not paid and due by today, in this group; the wallet balance is not taken off.
@override@JsonKey(defaultValue: 0) final  num unpaidDueAmount;
@override@JsonKey(fromJson: parseDay) final  DateTime? nextPaymentDate;

/// Create a copy of StudentBilling
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentBillingCopyWith<_StudentBilling> get copyWith => __$StudentBillingCopyWithImpl<_StudentBilling>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentBilling&&(identical(other.currentPeriodStart, currentPeriodStart) || other.currentPeriodStart == currentPeriodStart)&&(identical(other.currentPeriodEnd, currentPeriodEnd) || other.currentPeriodEnd == currentPeriodEnd)&&(identical(other.currentAmount, currentAmount) || other.currentAmount == currentAmount)&&(identical(other.isPaid, isPaid) || other.isPaid == isPaid)&&(identical(other.unpaidDueAmount, unpaidDueAmount) || other.unpaidDueAmount == unpaidDueAmount)&&(identical(other.nextPaymentDate, nextPaymentDate) || other.nextPaymentDate == nextPaymentDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPeriodStart,currentPeriodEnd,currentAmount,isPaid,unpaidDueAmount,nextPaymentDate);
}

@override
String toString() {
    return 'StudentBilling(currentPeriodStart: $currentPeriodStart, currentPeriodEnd: $currentPeriodEnd, currentAmount: $currentAmount, isPaid: $isPaid, unpaidDueAmount: $unpaidDueAmount, nextPaymentDate: $nextPaymentDate)';
}


}

/// @nodoc
abstract mixin class _$StudentBillingCopyWith<$Res> implements $StudentBillingCopyWith<$Res> {
  factory _$StudentBillingCopyWith(_StudentBilling value, $Res Function(_StudentBilling) _then) = __$StudentBillingCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDay) DateTime? currentPeriodStart,@JsonKey(fromJson: parseDay) DateTime? currentPeriodEnd,@JsonKey(fromJson: looseNum) num? currentAmount,@JsonKey(name: 'currentStatus', fromJson: _isPaid) bool isPaid,@JsonKey(defaultValue: 0) num unpaidDueAmount,@JsonKey(fromJson: parseDay) DateTime? nextPaymentDate
});




}
/// @nodoc
class __$StudentBillingCopyWithImpl<$Res>
    implements _$StudentBillingCopyWith<$Res> {
  __$StudentBillingCopyWithImpl(this._self, this._then);

  final _StudentBilling _self;
  final $Res Function(_StudentBilling) _then;

/// Create a copy of StudentBilling
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPeriodStart = freezed,Object? currentPeriodEnd = freezed,Object? currentAmount = freezed,Object? isPaid = null,Object? unpaidDueAmount = null,Object? nextPaymentDate = freezed,}) {
  return _then(_StudentBilling(
currentPeriodStart: freezed == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,currentPeriodEnd: freezed == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,currentAmount: freezed == currentAmount ? _self.currentAmount : currentAmount // ignore: cast_nullable_to_non_nullable
as num?,isPaid: null == isPaid ? _self.isPaid : isPaid // ignore: cast_nullable_to_non_nullable
as bool,unpaidDueAmount: null == unpaidDueAmount ? _self.unpaidDueAmount : unpaidDueAmount // ignore: cast_nullable_to_non_nullable
as num,nextPaymentDate: freezed == nextPaymentDate ? _self.nextPaymentDate : nextPaymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
