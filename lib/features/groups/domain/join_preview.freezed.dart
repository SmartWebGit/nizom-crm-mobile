// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JoinPreviewOption {

@JsonKey(fromJson: parseDate) DateTime? get periodStart;/// The day the next period starts: this one runs to the day before.
@JsonKey(fromJson: parseDate) DateTime? get periodEnd;@JsonKey(fromJson: looseInt) int? get lessonsLeft;@JsonKey(fromJson: looseInt) int? get lessonsTotal; num? get amount;/// The same sum before rounding to a whole somoni.
 num? get exactAmount;
/// Create a copy of JoinPreviewOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinPreviewOptionCopyWith<JoinPreviewOption> get copyWith => _$JoinPreviewOptionCopyWithImpl<JoinPreviewOption>(this as JoinPreviewOption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JoinPreviewOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinPreviewOption&&(identical(other.periodStart, _this.periodStart) || other.periodStart == _this.periodStart)&&(identical(other.periodEnd, _this.periodEnd) || other.periodEnd == _this.periodEnd)&&(identical(other.lessonsLeft, _this.lessonsLeft) || other.lessonsLeft == _this.lessonsLeft)&&(identical(other.lessonsTotal, _this.lessonsTotal) || other.lessonsTotal == _this.lessonsTotal)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.exactAmount, _this.exactAmount) || other.exactAmount == _this.exactAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JoinPreviewOption;
  return Object.hash(runtimeType,_this.periodStart,_this.periodEnd,_this.lessonsLeft,_this.lessonsTotal,_this.amount,_this.exactAmount);
}

@override
String toString() {
  final _this = this as JoinPreviewOption;
  return 'JoinPreviewOption(periodStart: ${_this.periodStart}, periodEnd: ${_this.periodEnd}, lessonsLeft: ${_this.lessonsLeft}, lessonsTotal: ${_this.lessonsTotal}, amount: ${_this.amount}, exactAmount: ${_this.exactAmount})';
}


}

/// @nodoc
abstract mixin class $JoinPreviewOptionCopyWith<$Res>  {
  factory $JoinPreviewOptionCopyWith(JoinPreviewOption value, $Res Function(JoinPreviewOption) _then) = _$JoinPreviewOptionCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? periodStart,@JsonKey(fromJson: parseDate) DateTime? periodEnd,@JsonKey(fromJson: looseInt) int? lessonsLeft,@JsonKey(fromJson: looseInt) int? lessonsTotal, num? amount, num? exactAmount
});




}
/// @nodoc
class _$JoinPreviewOptionCopyWithImpl<$Res>
    implements $JoinPreviewOptionCopyWith<$Res> {
  _$JoinPreviewOptionCopyWithImpl(this._self, this._then);

  final JoinPreviewOption _self;
  final $Res Function(JoinPreviewOption) _then;

/// Create a copy of JoinPreviewOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? periodStart = freezed,Object? periodEnd = freezed,Object? lessonsLeft = freezed,Object? lessonsTotal = freezed,Object? amount = freezed,Object? exactAmount = freezed,}) {
  return _then(JoinPreviewOption(
periodStart: freezed == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,periodEnd: freezed == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,lessonsLeft: freezed == lessonsLeft ? _self.lessonsLeft : lessonsLeft // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,exactAmount: freezed == exactAmount ? _self.exactAmount : exactAmount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [JoinPreviewOption].
extension JoinPreviewOptionPatterns on JoinPreviewOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinPreviewOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinPreviewOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinPreviewOption value)  $default,){
final _that = this;
switch (_that) {
case _JoinPreviewOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinPreviewOption value)?  $default,){
final _that = this;
switch (_that) {
case _JoinPreviewOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd, @JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal,  num? amount,  num? exactAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinPreviewOption() when $default != null:
return $default(_that.periodStart,_that.periodEnd,_that.lessonsLeft,_that.lessonsTotal,_that.amount,_that.exactAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd, @JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal,  num? amount,  num? exactAmount)  $default,) {final _that = this;
switch (_that) {
case _JoinPreviewOption():
return $default(_that.periodStart,_that.periodEnd,_that.lessonsLeft,_that.lessonsTotal,_that.amount,_that.exactAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd, @JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal,  num? amount,  num? exactAmount)?  $default,) {final _that = this;
switch (_that) {
case _JoinPreviewOption() when $default != null:
return $default(_that.periodStart,_that.periodEnd,_that.lessonsLeft,_that.lessonsTotal,_that.amount,_that.exactAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _JoinPreviewOption implements JoinPreviewOption {
  const _JoinPreviewOption({@JsonKey(fromJson: parseDate) this.periodStart, @JsonKey(fromJson: parseDate) this.periodEnd, @JsonKey(fromJson: looseInt) this.lessonsLeft, @JsonKey(fromJson: looseInt) this.lessonsTotal, this.amount, this.exactAmount});
  factory _JoinPreviewOption.fromJson(Map<String, dynamic> json) => _$JoinPreviewOptionFromJson(json);

@override@JsonKey(fromJson: parseDate) final  DateTime? periodStart;
/// The day the next period starts: this one runs to the day before.
@override@JsonKey(fromJson: parseDate) final  DateTime? periodEnd;
@override@JsonKey(fromJson: looseInt) final  int? lessonsLeft;
@override@JsonKey(fromJson: looseInt) final  int? lessonsTotal;
@override final  num? amount;
/// The same sum before rounding to a whole somoni.
@override final  num? exactAmount;

/// Create a copy of JoinPreviewOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinPreviewOptionCopyWith<_JoinPreviewOption> get copyWith => __$JoinPreviewOptionCopyWithImpl<_JoinPreviewOption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinPreviewOption&&(identical(other.periodStart, periodStart) || other.periodStart == periodStart)&&(identical(other.periodEnd, periodEnd) || other.periodEnd == periodEnd)&&(identical(other.lessonsLeft, lessonsLeft) || other.lessonsLeft == lessonsLeft)&&(identical(other.lessonsTotal, lessonsTotal) || other.lessonsTotal == lessonsTotal)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.exactAmount, exactAmount) || other.exactAmount == exactAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,periodStart,periodEnd,lessonsLeft,lessonsTotal,amount,exactAmount);
}

@override
String toString() {
    return 'JoinPreviewOption(periodStart: $periodStart, periodEnd: $periodEnd, lessonsLeft: $lessonsLeft, lessonsTotal: $lessonsTotal, amount: $amount, exactAmount: $exactAmount)';
}


}

/// @nodoc
abstract mixin class _$JoinPreviewOptionCopyWith<$Res> implements $JoinPreviewOptionCopyWith<$Res> {
  factory _$JoinPreviewOptionCopyWith(_JoinPreviewOption value, $Res Function(_JoinPreviewOption) _then) = __$JoinPreviewOptionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? periodStart,@JsonKey(fromJson: parseDate) DateTime? periodEnd,@JsonKey(fromJson: looseInt) int? lessonsLeft,@JsonKey(fromJson: looseInt) int? lessonsTotal, num? amount, num? exactAmount
});




}
/// @nodoc
class __$JoinPreviewOptionCopyWithImpl<$Res>
    implements _$JoinPreviewOptionCopyWith<$Res> {
  __$JoinPreviewOptionCopyWithImpl(this._self, this._then);

  final _JoinPreviewOption _self;
  final $Res Function(_JoinPreviewOption) _then;

/// Create a copy of JoinPreviewOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? periodStart = freezed,Object? periodEnd = freezed,Object? lessonsLeft = freezed,Object? lessonsTotal = freezed,Object? amount = freezed,Object? exactAmount = freezed,}) {
  return _then(_JoinPreviewOption(
periodStart: freezed == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,periodEnd: freezed == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,lessonsLeft: freezed == lessonsLeft ? _self.lessonsLeft : lessonsLeft // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,exactAmount: freezed == exactAmount ? _self.exactAmount : exactAmount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}


/// @nodoc
mixin _$JoinPreview {

@JsonKey(fromJson: parseDate) DateTime? get periodStart;@JsonKey(fromJson: parseDate) DateTime? get periodEnd;@JsonKey(fromJson: looseInt) int? get lessonsLeft;@JsonKey(fromJson: looseInt) int? get lessonsTotal; num? get amount; num? get discountAmount;/// The group started today with an earlier billing start: the choice is mandatory.
@JsonKey(defaultValue: false) bool get choiceRequired; JoinPreviewOption? get fullOption; JoinPreviewOption? get lessonsOption;@JsonKey(fromJson: JoinPeriodStatus.fromJson) JoinPeriodStatus get periodStatus;
/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinPreviewCopyWith<JoinPreview> get copyWith => _$JoinPreviewCopyWithImpl<JoinPreview>(this as JoinPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JoinPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinPreview&&(identical(other.periodStart, _this.periodStart) || other.periodStart == _this.periodStart)&&(identical(other.periodEnd, _this.periodEnd) || other.periodEnd == _this.periodEnd)&&(identical(other.lessonsLeft, _this.lessonsLeft) || other.lessonsLeft == _this.lessonsLeft)&&(identical(other.lessonsTotal, _this.lessonsTotal) || other.lessonsTotal == _this.lessonsTotal)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.choiceRequired, _this.choiceRequired) || other.choiceRequired == _this.choiceRequired)&&(identical(other.fullOption, _this.fullOption) || other.fullOption == _this.fullOption)&&(identical(other.lessonsOption, _this.lessonsOption) || other.lessonsOption == _this.lessonsOption)&&(identical(other.periodStatus, _this.periodStatus) || other.periodStatus == _this.periodStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JoinPreview;
  return Object.hash(runtimeType,_this.periodStart,_this.periodEnd,_this.lessonsLeft,_this.lessonsTotal,_this.amount,_this.discountAmount,_this.choiceRequired,_this.fullOption,_this.lessonsOption,_this.periodStatus);
}

@override
String toString() {
  final _this = this as JoinPreview;
  return 'JoinPreview(periodStart: ${_this.periodStart}, periodEnd: ${_this.periodEnd}, lessonsLeft: ${_this.lessonsLeft}, lessonsTotal: ${_this.lessonsTotal}, amount: ${_this.amount}, discountAmount: ${_this.discountAmount}, choiceRequired: ${_this.choiceRequired}, fullOption: ${_this.fullOption}, lessonsOption: ${_this.lessonsOption}, periodStatus: ${_this.periodStatus})';
}


}

/// @nodoc
abstract mixin class $JoinPreviewCopyWith<$Res>  {
  factory $JoinPreviewCopyWith(JoinPreview value, $Res Function(JoinPreview) _then) = _$JoinPreviewCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? periodStart,@JsonKey(fromJson: parseDate) DateTime? periodEnd,@JsonKey(fromJson: looseInt) int? lessonsLeft,@JsonKey(fromJson: looseInt) int? lessonsTotal, num? amount, num? discountAmount,@JsonKey(defaultValue: false) bool choiceRequired, JoinPreviewOption? fullOption, JoinPreviewOption? lessonsOption,@JsonKey(fromJson: JoinPeriodStatus.fromJson) JoinPeriodStatus periodStatus
});


$JoinPreviewOptionCopyWith<$Res>? get fullOption;$JoinPreviewOptionCopyWith<$Res>? get lessonsOption;

}
/// @nodoc
class _$JoinPreviewCopyWithImpl<$Res>
    implements $JoinPreviewCopyWith<$Res> {
  _$JoinPreviewCopyWithImpl(this._self, this._then);

  final JoinPreview _self;
  final $Res Function(JoinPreview) _then;

/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? periodStart = freezed,Object? periodEnd = freezed,Object? lessonsLeft = freezed,Object? lessonsTotal = freezed,Object? amount = freezed,Object? discountAmount = freezed,Object? choiceRequired = null,Object? fullOption = freezed,Object? lessonsOption = freezed,Object? periodStatus = null,}) {
  return _then(JoinPreview(
periodStart: freezed == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,periodEnd: freezed == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,lessonsLeft: freezed == lessonsLeft ? _self.lessonsLeft : lessonsLeft // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,choiceRequired: null == choiceRequired ? _self.choiceRequired : choiceRequired // ignore: cast_nullable_to_non_nullable
as bool,fullOption: freezed == fullOption ? _self.fullOption : fullOption // ignore: cast_nullable_to_non_nullable
as JoinPreviewOption?,lessonsOption: freezed == lessonsOption ? _self.lessonsOption : lessonsOption // ignore: cast_nullable_to_non_nullable
as JoinPreviewOption?,periodStatus: null == periodStatus ? _self.periodStatus : periodStatus // ignore: cast_nullable_to_non_nullable
as JoinPeriodStatus,
  ));
}
/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinPreviewOptionCopyWith<$Res>? get fullOption {
    if (_self.fullOption == null) {
    return null;
  }

  return $JoinPreviewOptionCopyWith<$Res>(_self.fullOption!, (value) {
    return _then(_self.copyWith(fullOption: value));
  });
}/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinPreviewOptionCopyWith<$Res>? get lessonsOption {
    if (_self.lessonsOption == null) {
    return null;
  }

  return $JoinPreviewOptionCopyWith<$Res>(_self.lessonsOption!, (value) {
    return _then(_self.copyWith(lessonsOption: value));
  });
}
}


/// Adds pattern-matching-related methods to [JoinPreview].
extension JoinPreviewPatterns on JoinPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinPreview value)  $default,){
final _that = this;
switch (_that) {
case _JoinPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinPreview value)?  $default,){
final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd, @JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal,  num? amount,  num? discountAmount, @JsonKey(defaultValue: false)  bool choiceRequired,  JoinPreviewOption? fullOption,  JoinPreviewOption? lessonsOption, @JsonKey(fromJson: JoinPeriodStatus.fromJson)  JoinPeriodStatus periodStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
return $default(_that.periodStart,_that.periodEnd,_that.lessonsLeft,_that.lessonsTotal,_that.amount,_that.discountAmount,_that.choiceRequired,_that.fullOption,_that.lessonsOption,_that.periodStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd, @JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal,  num? amount,  num? discountAmount, @JsonKey(defaultValue: false)  bool choiceRequired,  JoinPreviewOption? fullOption,  JoinPreviewOption? lessonsOption, @JsonKey(fromJson: JoinPeriodStatus.fromJson)  JoinPeriodStatus periodStatus)  $default,) {final _that = this;
switch (_that) {
case _JoinPreview():
return $default(_that.periodStart,_that.periodEnd,_that.lessonsLeft,_that.lessonsTotal,_that.amount,_that.discountAmount,_that.choiceRequired,_that.fullOption,_that.lessonsOption,_that.periodStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: parseDate)  DateTime? periodStart, @JsonKey(fromJson: parseDate)  DateTime? periodEnd, @JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal,  num? amount,  num? discountAmount, @JsonKey(defaultValue: false)  bool choiceRequired,  JoinPreviewOption? fullOption,  JoinPreviewOption? lessonsOption, @JsonKey(fromJson: JoinPeriodStatus.fromJson)  JoinPeriodStatus periodStatus)?  $default,) {final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
return $default(_that.periodStart,_that.periodEnd,_that.lessonsLeft,_that.lessonsTotal,_that.amount,_that.discountAmount,_that.choiceRequired,_that.fullOption,_that.lessonsOption,_that.periodStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _JoinPreview extends JoinPreview {
  const _JoinPreview({@JsonKey(fromJson: parseDate) this.periodStart, @JsonKey(fromJson: parseDate) this.periodEnd, @JsonKey(fromJson: looseInt) this.lessonsLeft, @JsonKey(fromJson: looseInt) this.lessonsTotal, this.amount, this.discountAmount, @JsonKey(defaultValue: false) required this.choiceRequired, this.fullOption, this.lessonsOption, @JsonKey(fromJson: JoinPeriodStatus.fromJson) this.periodStatus = JoinPeriodStatus.newCharge}): super._();
  factory _JoinPreview.fromJson(Map<String, dynamic> json) => _$JoinPreviewFromJson(json);

@override@JsonKey(fromJson: parseDate) final  DateTime? periodStart;
@override@JsonKey(fromJson: parseDate) final  DateTime? periodEnd;
@override@JsonKey(fromJson: looseInt) final  int? lessonsLeft;
@override@JsonKey(fromJson: looseInt) final  int? lessonsTotal;
@override final  num? amount;
@override final  num? discountAmount;
/// The group started today with an earlier billing start: the choice is mandatory.
@override@JsonKey(defaultValue: false) final  bool choiceRequired;
@override final  JoinPreviewOption? fullOption;
@override final  JoinPreviewOption? lessonsOption;
@override@JsonKey(fromJson: JoinPeriodStatus.fromJson) final  JoinPeriodStatus periodStatus;

/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinPreviewCopyWith<_JoinPreview> get copyWith => __$JoinPreviewCopyWithImpl<_JoinPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinPreview&&(identical(other.periodStart, periodStart) || other.periodStart == periodStart)&&(identical(other.periodEnd, periodEnd) || other.periodEnd == periodEnd)&&(identical(other.lessonsLeft, lessonsLeft) || other.lessonsLeft == lessonsLeft)&&(identical(other.lessonsTotal, lessonsTotal) || other.lessonsTotal == lessonsTotal)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.choiceRequired, choiceRequired) || other.choiceRequired == choiceRequired)&&(identical(other.fullOption, fullOption) || other.fullOption == fullOption)&&(identical(other.lessonsOption, lessonsOption) || other.lessonsOption == lessonsOption)&&(identical(other.periodStatus, periodStatus) || other.periodStatus == periodStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,periodStart,periodEnd,lessonsLeft,lessonsTotal,amount,discountAmount,choiceRequired,fullOption,lessonsOption,periodStatus);
}

@override
String toString() {
    return 'JoinPreview(periodStart: $periodStart, periodEnd: $periodEnd, lessonsLeft: $lessonsLeft, lessonsTotal: $lessonsTotal, amount: $amount, discountAmount: $discountAmount, choiceRequired: $choiceRequired, fullOption: $fullOption, lessonsOption: $lessonsOption, periodStatus: $periodStatus)';
}


}

/// @nodoc
abstract mixin class _$JoinPreviewCopyWith<$Res> implements $JoinPreviewCopyWith<$Res> {
  factory _$JoinPreviewCopyWith(_JoinPreview value, $Res Function(_JoinPreview) _then) = __$JoinPreviewCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: parseDate) DateTime? periodStart,@JsonKey(fromJson: parseDate) DateTime? periodEnd,@JsonKey(fromJson: looseInt) int? lessonsLeft,@JsonKey(fromJson: looseInt) int? lessonsTotal, num? amount, num? discountAmount,@JsonKey(defaultValue: false) bool choiceRequired, JoinPreviewOption? fullOption, JoinPreviewOption? lessonsOption,@JsonKey(fromJson: JoinPeriodStatus.fromJson) JoinPeriodStatus periodStatus
});


@override $JoinPreviewOptionCopyWith<$Res>? get fullOption;@override $JoinPreviewOptionCopyWith<$Res>? get lessonsOption;

}
/// @nodoc
class __$JoinPreviewCopyWithImpl<$Res>
    implements _$JoinPreviewCopyWith<$Res> {
  __$JoinPreviewCopyWithImpl(this._self, this._then);

  final _JoinPreview _self;
  final $Res Function(_JoinPreview) _then;

/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? periodStart = freezed,Object? periodEnd = freezed,Object? lessonsLeft = freezed,Object? lessonsTotal = freezed,Object? amount = freezed,Object? discountAmount = freezed,Object? choiceRequired = null,Object? fullOption = freezed,Object? lessonsOption = freezed,Object? periodStatus = null,}) {
  return _then(_JoinPreview(
periodStart: freezed == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,periodEnd: freezed == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,lessonsLeft: freezed == lessonsLeft ? _self.lessonsLeft : lessonsLeft // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,choiceRequired: null == choiceRequired ? _self.choiceRequired : choiceRequired // ignore: cast_nullable_to_non_nullable
as bool,fullOption: freezed == fullOption ? _self.fullOption : fullOption // ignore: cast_nullable_to_non_nullable
as JoinPreviewOption?,lessonsOption: freezed == lessonsOption ? _self.lessonsOption : lessonsOption // ignore: cast_nullable_to_non_nullable
as JoinPreviewOption?,periodStatus: null == periodStatus ? _self.periodStatus : periodStatus // ignore: cast_nullable_to_non_nullable
as JoinPeriodStatus,
  ));
}

/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinPreviewOptionCopyWith<$Res>? get fullOption {
    if (_self.fullOption == null) {
    return null;
  }

  return $JoinPreviewOptionCopyWith<$Res>(_self.fullOption!, (value) {
    return _then(_self.copyWith(fullOption: value));
  });
}/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinPreviewOptionCopyWith<$Res>? get lessonsOption {
    if (_self.lessonsOption == null) {
    return null;
  }

  return $JoinPreviewOptionCopyWith<$Res>(_self.lessonsOption!, (value) {
    return _then(_self.copyWith(lessonsOption: value));
  });
}
}

// dart format on
