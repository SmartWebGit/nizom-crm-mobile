// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'activation_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ActivationPreview {

/// Payments count from a day before today: ask how the first period is paid.
@JsonKey(defaultValue: false) bool get choiceRequired;@JsonKey(defaultValue: 0) int get studentCount;@JsonKey(fromJson: parseDate) DateTime? get billingStartDate;@JsonKey(fromJson: parseDate) DateTime? get activationDate; num? get fullPrice;@JsonKey(fromJson: parseDate) DateTime? get lessonsPeriodStart;/// The day the next period starts: the first one runs to the day before.
@JsonKey(fromJson: parseDate) DateTime? get lessonsPeriodEnd;@JsonKey(fromJson: looseInt) int? get lessonsLeft;@JsonKey(fromJson: looseInt) int? get lessonsTotal; num? get lessonsAmount;/// Not `null`: the activation would be refused with this text (the billing start is too old).
@JsonKey(fromJson: nonEmptyString) String? get activationError;
/// Create a copy of ActivationPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivationPreviewCopyWith<ActivationPreview> get copyWith => _$ActivationPreviewCopyWithImpl<ActivationPreview>(this as ActivationPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ActivationPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivationPreview&&(identical(other.choiceRequired, _this.choiceRequired) || other.choiceRequired == _this.choiceRequired)&&(identical(other.studentCount, _this.studentCount) || other.studentCount == _this.studentCount)&&(identical(other.billingStartDate, _this.billingStartDate) || other.billingStartDate == _this.billingStartDate)&&(identical(other.activationDate, _this.activationDate) || other.activationDate == _this.activationDate)&&(identical(other.fullPrice, _this.fullPrice) || other.fullPrice == _this.fullPrice)&&(identical(other.lessonsPeriodStart, _this.lessonsPeriodStart) || other.lessonsPeriodStart == _this.lessonsPeriodStart)&&(identical(other.lessonsPeriodEnd, _this.lessonsPeriodEnd) || other.lessonsPeriodEnd == _this.lessonsPeriodEnd)&&(identical(other.lessonsLeft, _this.lessonsLeft) || other.lessonsLeft == _this.lessonsLeft)&&(identical(other.lessonsTotal, _this.lessonsTotal) || other.lessonsTotal == _this.lessonsTotal)&&(identical(other.lessonsAmount, _this.lessonsAmount) || other.lessonsAmount == _this.lessonsAmount)&&(identical(other.activationError, _this.activationError) || other.activationError == _this.activationError));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActivationPreview;
  return Object.hash(runtimeType,_this.choiceRequired,_this.studentCount,_this.billingStartDate,_this.activationDate,_this.fullPrice,_this.lessonsPeriodStart,_this.lessonsPeriodEnd,_this.lessonsLeft,_this.lessonsTotal,_this.lessonsAmount,_this.activationError);
}

@override
String toString() {
  final _this = this as ActivationPreview;
  return 'ActivationPreview(choiceRequired: ${_this.choiceRequired}, studentCount: ${_this.studentCount}, billingStartDate: ${_this.billingStartDate}, activationDate: ${_this.activationDate}, fullPrice: ${_this.fullPrice}, lessonsPeriodStart: ${_this.lessonsPeriodStart}, lessonsPeriodEnd: ${_this.lessonsPeriodEnd}, lessonsLeft: ${_this.lessonsLeft}, lessonsTotal: ${_this.lessonsTotal}, lessonsAmount: ${_this.lessonsAmount}, activationError: ${_this.activationError})';
}


}

/// @nodoc
abstract mixin class $ActivationPreviewCopyWith<$Res>  {
  factory $ActivationPreviewCopyWith(ActivationPreview value, $Res Function(ActivationPreview) _then) = _$ActivationPreviewCopyWithImpl;
@useResult
$Res call({
@JsonKey(defaultValue: false) bool choiceRequired,@JsonKey(defaultValue: 0) int studentCount,@JsonKey(fromJson: parseDate) DateTime? billingStartDate,@JsonKey(fromJson: parseDate) DateTime? activationDate, num? fullPrice,@JsonKey(fromJson: parseDate) DateTime? lessonsPeriodStart,@JsonKey(fromJson: parseDate) DateTime? lessonsPeriodEnd,@JsonKey(fromJson: looseInt) int? lessonsLeft,@JsonKey(fromJson: looseInt) int? lessonsTotal, num? lessonsAmount,@JsonKey(fromJson: nonEmptyString) String? activationError
});




}
/// @nodoc
class _$ActivationPreviewCopyWithImpl<$Res>
    implements $ActivationPreviewCopyWith<$Res> {
  _$ActivationPreviewCopyWithImpl(this._self, this._then);

  final ActivationPreview _self;
  final $Res Function(ActivationPreview) _then;

/// Create a copy of ActivationPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? choiceRequired = null,Object? studentCount = null,Object? billingStartDate = freezed,Object? activationDate = freezed,Object? fullPrice = freezed,Object? lessonsPeriodStart = freezed,Object? lessonsPeriodEnd = freezed,Object? lessonsLeft = freezed,Object? lessonsTotal = freezed,Object? lessonsAmount = freezed,Object? activationError = freezed,}) {
  return _then(ActivationPreview(
choiceRequired: null == choiceRequired ? _self.choiceRequired : choiceRequired // ignore: cast_nullable_to_non_nullable
as bool,studentCount: null == studentCount ? _self.studentCount : studentCount // ignore: cast_nullable_to_non_nullable
as int,billingStartDate: freezed == billingStartDate ? _self.billingStartDate : billingStartDate // ignore: cast_nullable_to_non_nullable
as DateTime?,activationDate: freezed == activationDate ? _self.activationDate : activationDate // ignore: cast_nullable_to_non_nullable
as DateTime?,fullPrice: freezed == fullPrice ? _self.fullPrice : fullPrice // ignore: cast_nullable_to_non_nullable
as num?,lessonsPeriodStart: freezed == lessonsPeriodStart ? _self.lessonsPeriodStart : lessonsPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,lessonsPeriodEnd: freezed == lessonsPeriodEnd ? _self.lessonsPeriodEnd : lessonsPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,lessonsLeft: freezed == lessonsLeft ? _self.lessonsLeft : lessonsLeft // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,lessonsAmount: freezed == lessonsAmount ? _self.lessonsAmount : lessonsAmount // ignore: cast_nullable_to_non_nullable
as num?,activationError: freezed == activationError ? _self.activationError : activationError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ActivationPreview].
extension ActivationPreviewPatterns on ActivationPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivationPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivationPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivationPreview value)  $default,){
final _that = this;
switch (_that) {
case _ActivationPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivationPreview value)?  $default,){
final _that = this;
switch (_that) {
case _ActivationPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: false)  bool choiceRequired, @JsonKey(defaultValue: 0)  int studentCount, @JsonKey(fromJson: parseDate)  DateTime? billingStartDate, @JsonKey(fromJson: parseDate)  DateTime? activationDate,  num? fullPrice, @JsonKey(fromJson: parseDate)  DateTime? lessonsPeriodStart, @JsonKey(fromJson: parseDate)  DateTime? lessonsPeriodEnd, @JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal,  num? lessonsAmount, @JsonKey(fromJson: nonEmptyString)  String? activationError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivationPreview() when $default != null:
return $default(_that.choiceRequired,_that.studentCount,_that.billingStartDate,_that.activationDate,_that.fullPrice,_that.lessonsPeriodStart,_that.lessonsPeriodEnd,_that.lessonsLeft,_that.lessonsTotal,_that.lessonsAmount,_that.activationError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(defaultValue: false)  bool choiceRequired, @JsonKey(defaultValue: 0)  int studentCount, @JsonKey(fromJson: parseDate)  DateTime? billingStartDate, @JsonKey(fromJson: parseDate)  DateTime? activationDate,  num? fullPrice, @JsonKey(fromJson: parseDate)  DateTime? lessonsPeriodStart, @JsonKey(fromJson: parseDate)  DateTime? lessonsPeriodEnd, @JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal,  num? lessonsAmount, @JsonKey(fromJson: nonEmptyString)  String? activationError)  $default,) {final _that = this;
switch (_that) {
case _ActivationPreview():
return $default(_that.choiceRequired,_that.studentCount,_that.billingStartDate,_that.activationDate,_that.fullPrice,_that.lessonsPeriodStart,_that.lessonsPeriodEnd,_that.lessonsLeft,_that.lessonsTotal,_that.lessonsAmount,_that.activationError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(defaultValue: false)  bool choiceRequired, @JsonKey(defaultValue: 0)  int studentCount, @JsonKey(fromJson: parseDate)  DateTime? billingStartDate, @JsonKey(fromJson: parseDate)  DateTime? activationDate,  num? fullPrice, @JsonKey(fromJson: parseDate)  DateTime? lessonsPeriodStart, @JsonKey(fromJson: parseDate)  DateTime? lessonsPeriodEnd, @JsonKey(fromJson: looseInt)  int? lessonsLeft, @JsonKey(fromJson: looseInt)  int? lessonsTotal,  num? lessonsAmount, @JsonKey(fromJson: nonEmptyString)  String? activationError)?  $default,) {final _that = this;
switch (_that) {
case _ActivationPreview() when $default != null:
return $default(_that.choiceRequired,_that.studentCount,_that.billingStartDate,_that.activationDate,_that.fullPrice,_that.lessonsPeriodStart,_that.lessonsPeriodEnd,_that.lessonsLeft,_that.lessonsTotal,_that.lessonsAmount,_that.activationError);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ActivationPreview implements ActivationPreview {
  const _ActivationPreview({@JsonKey(defaultValue: false) required this.choiceRequired, @JsonKey(defaultValue: 0) required this.studentCount, @JsonKey(fromJson: parseDate) this.billingStartDate, @JsonKey(fromJson: parseDate) this.activationDate, this.fullPrice, @JsonKey(fromJson: parseDate) this.lessonsPeriodStart, @JsonKey(fromJson: parseDate) this.lessonsPeriodEnd, @JsonKey(fromJson: looseInt) this.lessonsLeft, @JsonKey(fromJson: looseInt) this.lessonsTotal, this.lessonsAmount, @JsonKey(fromJson: nonEmptyString) this.activationError});
  factory _ActivationPreview.fromJson(Map<String, dynamic> json) => _$ActivationPreviewFromJson(json);

/// Payments count from a day before today: ask how the first period is paid.
@override@JsonKey(defaultValue: false) final  bool choiceRequired;
@override@JsonKey(defaultValue: 0) final  int studentCount;
@override@JsonKey(fromJson: parseDate) final  DateTime? billingStartDate;
@override@JsonKey(fromJson: parseDate) final  DateTime? activationDate;
@override final  num? fullPrice;
@override@JsonKey(fromJson: parseDate) final  DateTime? lessonsPeriodStart;
/// The day the next period starts: the first one runs to the day before.
@override@JsonKey(fromJson: parseDate) final  DateTime? lessonsPeriodEnd;
@override@JsonKey(fromJson: looseInt) final  int? lessonsLeft;
@override@JsonKey(fromJson: looseInt) final  int? lessonsTotal;
@override final  num? lessonsAmount;
/// Not `null`: the activation would be refused with this text (the billing start is too old).
@override@JsonKey(fromJson: nonEmptyString) final  String? activationError;

/// Create a copy of ActivationPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivationPreviewCopyWith<_ActivationPreview> get copyWith => __$ActivationPreviewCopyWithImpl<_ActivationPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivationPreview&&(identical(other.choiceRequired, choiceRequired) || other.choiceRequired == choiceRequired)&&(identical(other.studentCount, studentCount) || other.studentCount == studentCount)&&(identical(other.billingStartDate, billingStartDate) || other.billingStartDate == billingStartDate)&&(identical(other.activationDate, activationDate) || other.activationDate == activationDate)&&(identical(other.fullPrice, fullPrice) || other.fullPrice == fullPrice)&&(identical(other.lessonsPeriodStart, lessonsPeriodStart) || other.lessonsPeriodStart == lessonsPeriodStart)&&(identical(other.lessonsPeriodEnd, lessonsPeriodEnd) || other.lessonsPeriodEnd == lessonsPeriodEnd)&&(identical(other.lessonsLeft, lessonsLeft) || other.lessonsLeft == lessonsLeft)&&(identical(other.lessonsTotal, lessonsTotal) || other.lessonsTotal == lessonsTotal)&&(identical(other.lessonsAmount, lessonsAmount) || other.lessonsAmount == lessonsAmount)&&(identical(other.activationError, activationError) || other.activationError == activationError));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,choiceRequired,studentCount,billingStartDate,activationDate,fullPrice,lessonsPeriodStart,lessonsPeriodEnd,lessonsLeft,lessonsTotal,lessonsAmount,activationError);
}

@override
String toString() {
    return 'ActivationPreview(choiceRequired: $choiceRequired, studentCount: $studentCount, billingStartDate: $billingStartDate, activationDate: $activationDate, fullPrice: $fullPrice, lessonsPeriodStart: $lessonsPeriodStart, lessonsPeriodEnd: $lessonsPeriodEnd, lessonsLeft: $lessonsLeft, lessonsTotal: $lessonsTotal, lessonsAmount: $lessonsAmount, activationError: $activationError)';
}


}

/// @nodoc
abstract mixin class _$ActivationPreviewCopyWith<$Res> implements $ActivationPreviewCopyWith<$Res> {
  factory _$ActivationPreviewCopyWith(_ActivationPreview value, $Res Function(_ActivationPreview) _then) = __$ActivationPreviewCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(defaultValue: false) bool choiceRequired,@JsonKey(defaultValue: 0) int studentCount,@JsonKey(fromJson: parseDate) DateTime? billingStartDate,@JsonKey(fromJson: parseDate) DateTime? activationDate, num? fullPrice,@JsonKey(fromJson: parseDate) DateTime? lessonsPeriodStart,@JsonKey(fromJson: parseDate) DateTime? lessonsPeriodEnd,@JsonKey(fromJson: looseInt) int? lessonsLeft,@JsonKey(fromJson: looseInt) int? lessonsTotal, num? lessonsAmount,@JsonKey(fromJson: nonEmptyString) String? activationError
});




}
/// @nodoc
class __$ActivationPreviewCopyWithImpl<$Res>
    implements _$ActivationPreviewCopyWith<$Res> {
  __$ActivationPreviewCopyWithImpl(this._self, this._then);

  final _ActivationPreview _self;
  final $Res Function(_ActivationPreview) _then;

/// Create a copy of ActivationPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? choiceRequired = null,Object? studentCount = null,Object? billingStartDate = freezed,Object? activationDate = freezed,Object? fullPrice = freezed,Object? lessonsPeriodStart = freezed,Object? lessonsPeriodEnd = freezed,Object? lessonsLeft = freezed,Object? lessonsTotal = freezed,Object? lessonsAmount = freezed,Object? activationError = freezed,}) {
  return _then(_ActivationPreview(
choiceRequired: null == choiceRequired ? _self.choiceRequired : choiceRequired // ignore: cast_nullable_to_non_nullable
as bool,studentCount: null == studentCount ? _self.studentCount : studentCount // ignore: cast_nullable_to_non_nullable
as int,billingStartDate: freezed == billingStartDate ? _self.billingStartDate : billingStartDate // ignore: cast_nullable_to_non_nullable
as DateTime?,activationDate: freezed == activationDate ? _self.activationDate : activationDate // ignore: cast_nullable_to_non_nullable
as DateTime?,fullPrice: freezed == fullPrice ? _self.fullPrice : fullPrice // ignore: cast_nullable_to_non_nullable
as num?,lessonsPeriodStart: freezed == lessonsPeriodStart ? _self.lessonsPeriodStart : lessonsPeriodStart // ignore: cast_nullable_to_non_nullable
as DateTime?,lessonsPeriodEnd: freezed == lessonsPeriodEnd ? _self.lessonsPeriodEnd : lessonsPeriodEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,lessonsLeft: freezed == lessonsLeft ? _self.lessonsLeft : lessonsLeft // ignore: cast_nullable_to_non_nullable
as int?,lessonsTotal: freezed == lessonsTotal ? _self.lessonsTotal : lessonsTotal // ignore: cast_nullable_to_non_nullable
as int?,lessonsAmount: freezed == lessonsAmount ? _self.lessonsAmount : lessonsAmount // ignore: cast_nullable_to_non_nullable
as num?,activationError: freezed == activationError ? _self.activationError : activationError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
