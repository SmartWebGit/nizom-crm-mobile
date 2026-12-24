// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_template.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReportTemplate {

 int get id;@JsonKey(fromJson: trimmedString) String get name;@JsonKey(defaultValue: false) bool get isShared;@JsonKey(defaultValue: false) bool get canEdit;@JsonKey(fromJson: nonEmptyString) String? get ownerName;/// `null`: the template names no period, the report's own default is taken.
@JsonKey(fromJson: ReportPeriodPreset.parse) ReportPeriodPreset? get periodPreset;/// Filters, columns, grouping and order, without a period.
@JsonKey(fromJson: _readSettings) ReportQuery get settings;
/// Create a copy of ReportTemplate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportTemplateCopyWith<ReportTemplate> get copyWith => _$ReportTemplateCopyWithImpl<ReportTemplate>(this as ReportTemplate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportTemplate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportTemplate&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isShared, _this.isShared) || other.isShared == _this.isShared)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.ownerName, _this.ownerName) || other.ownerName == _this.ownerName)&&(identical(other.periodPreset, _this.periodPreset) || other.periodPreset == _this.periodPreset)&&(identical(other.settings, _this.settings) || other.settings == _this.settings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReportTemplate;
  return Object.hash(runtimeType,_this.id,_this.name,_this.isShared,_this.canEdit,_this.ownerName,_this.periodPreset,_this.settings);
}

@override
String toString() {
  final _this = this as ReportTemplate;
  return 'ReportTemplate(id: ${_this.id}, name: ${_this.name}, isShared: ${_this.isShared}, canEdit: ${_this.canEdit}, ownerName: ${_this.ownerName}, periodPreset: ${_this.periodPreset}, settings: ${_this.settings})';
}


}

/// @nodoc
abstract mixin class $ReportTemplateCopyWith<$Res>  {
  factory $ReportTemplateCopyWith(ReportTemplate value, $Res Function(ReportTemplate) _then) = _$ReportTemplateCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(fromJson: trimmedString) String name,@JsonKey(defaultValue: false) bool isShared,@JsonKey(defaultValue: false) bool canEdit,@JsonKey(fromJson: nonEmptyString) String? ownerName,@JsonKey(fromJson: ReportPeriodPreset.parse) ReportPeriodPreset? periodPreset,@JsonKey(fromJson: _readSettings) ReportQuery settings
});


$ReportQueryCopyWith<$Res> get settings;

}
/// @nodoc
class _$ReportTemplateCopyWithImpl<$Res>
    implements $ReportTemplateCopyWith<$Res> {
  _$ReportTemplateCopyWithImpl(this._self, this._then);

  final ReportTemplate _self;
  final $Res Function(ReportTemplate) _then;

/// Create a copy of ReportTemplate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? isShared = null,Object? canEdit = null,Object? ownerName = freezed,Object? periodPreset = freezed,Object? settings = null,}) {
  return _then(ReportTemplate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isShared: null == isShared ? _self.isShared : isShared // ignore: cast_nullable_to_non_nullable
as bool,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,ownerName: freezed == ownerName ? _self.ownerName : ownerName // ignore: cast_nullable_to_non_nullable
as String?,periodPreset: freezed == periodPreset ? _self.periodPreset : periodPreset // ignore: cast_nullable_to_non_nullable
as ReportPeriodPreset?,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ReportQuery,
  ));
}
/// Create a copy of ReportTemplate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportQueryCopyWith<$Res> get settings {
  
  return $ReportQueryCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReportTemplate].
extension ReportTemplatePatterns on ReportTemplate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportTemplate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportTemplate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportTemplate value)  $default,){
final _that = this;
switch (_that) {
case _ReportTemplate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportTemplate value)?  $default,){
final _that = this;
switch (_that) {
case _ReportTemplate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(fromJson: trimmedString)  String name, @JsonKey(defaultValue: false)  bool isShared, @JsonKey(defaultValue: false)  bool canEdit, @JsonKey(fromJson: nonEmptyString)  String? ownerName, @JsonKey(fromJson: ReportPeriodPreset.parse)  ReportPeriodPreset? periodPreset, @JsonKey(fromJson: _readSettings)  ReportQuery settings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportTemplate() when $default != null:
return $default(_that.id,_that.name,_that.isShared,_that.canEdit,_that.ownerName,_that.periodPreset,_that.settings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(fromJson: trimmedString)  String name, @JsonKey(defaultValue: false)  bool isShared, @JsonKey(defaultValue: false)  bool canEdit, @JsonKey(fromJson: nonEmptyString)  String? ownerName, @JsonKey(fromJson: ReportPeriodPreset.parse)  ReportPeriodPreset? periodPreset, @JsonKey(fromJson: _readSettings)  ReportQuery settings)  $default,) {final _that = this;
switch (_that) {
case _ReportTemplate():
return $default(_that.id,_that.name,_that.isShared,_that.canEdit,_that.ownerName,_that.periodPreset,_that.settings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(fromJson: trimmedString)  String name, @JsonKey(defaultValue: false)  bool isShared, @JsonKey(defaultValue: false)  bool canEdit, @JsonKey(fromJson: nonEmptyString)  String? ownerName, @JsonKey(fromJson: ReportPeriodPreset.parse)  ReportPeriodPreset? periodPreset, @JsonKey(fromJson: _readSettings)  ReportQuery settings)?  $default,) {final _that = this;
switch (_that) {
case _ReportTemplate() when $default != null:
return $default(_that.id,_that.name,_that.isShared,_that.canEdit,_that.ownerName,_that.periodPreset,_that.settings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ReportTemplate extends ReportTemplate {
  const _ReportTemplate({required this.id, @JsonKey(fromJson: trimmedString) required this.name, @JsonKey(defaultValue: false) required this.isShared, @JsonKey(defaultValue: false) required this.canEdit, @JsonKey(fromJson: nonEmptyString) this.ownerName, @JsonKey(fromJson: ReportPeriodPreset.parse) this.periodPreset, @JsonKey(fromJson: _readSettings) required this.settings}): super._();
  factory _ReportTemplate.fromJson(Map<String, dynamic> json) => _$ReportTemplateFromJson(json);

@override final  int id;
@override@JsonKey(fromJson: trimmedString) final  String name;
@override@JsonKey(defaultValue: false) final  bool isShared;
@override@JsonKey(defaultValue: false) final  bool canEdit;
@override@JsonKey(fromJson: nonEmptyString) final  String? ownerName;
/// `null`: the template names no period, the report's own default is taken.
@override@JsonKey(fromJson: ReportPeriodPreset.parse) final  ReportPeriodPreset? periodPreset;
/// Filters, columns, grouping and order, without a period.
@override@JsonKey(fromJson: _readSettings) final  ReportQuery settings;

/// Create a copy of ReportTemplate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportTemplateCopyWith<_ReportTemplate> get copyWith => __$ReportTemplateCopyWithImpl<_ReportTemplate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportTemplate&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.isShared, isShared) || other.isShared == isShared)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.ownerName, ownerName) || other.ownerName == ownerName)&&(identical(other.periodPreset, periodPreset) || other.periodPreset == periodPreset)&&(identical(other.settings, settings) || other.settings == settings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,isShared,canEdit,ownerName,periodPreset,settings);
}

@override
String toString() {
    return 'ReportTemplate(id: $id, name: $name, isShared: $isShared, canEdit: $canEdit, ownerName: $ownerName, periodPreset: $periodPreset, settings: $settings)';
}


}

/// @nodoc
abstract mixin class _$ReportTemplateCopyWith<$Res> implements $ReportTemplateCopyWith<$Res> {
  factory _$ReportTemplateCopyWith(_ReportTemplate value, $Res Function(_ReportTemplate) _then) = __$ReportTemplateCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(fromJson: trimmedString) String name,@JsonKey(defaultValue: false) bool isShared,@JsonKey(defaultValue: false) bool canEdit,@JsonKey(fromJson: nonEmptyString) String? ownerName,@JsonKey(fromJson: ReportPeriodPreset.parse) ReportPeriodPreset? periodPreset,@JsonKey(fromJson: _readSettings) ReportQuery settings
});


@override $ReportQueryCopyWith<$Res> get settings;

}
/// @nodoc
class __$ReportTemplateCopyWithImpl<$Res>
    implements _$ReportTemplateCopyWith<$Res> {
  __$ReportTemplateCopyWithImpl(this._self, this._then);

  final _ReportTemplate _self;
  final $Res Function(_ReportTemplate) _then;

/// Create a copy of ReportTemplate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? isShared = null,Object? canEdit = null,Object? ownerName = freezed,Object? periodPreset = freezed,Object? settings = null,}) {
  return _then(_ReportTemplate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isShared: null == isShared ? _self.isShared : isShared // ignore: cast_nullable_to_non_nullable
as bool,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,ownerName: freezed == ownerName ? _self.ownerName : ownerName // ignore: cast_nullable_to_non_nullable
as String?,periodPreset: freezed == periodPreset ? _self.periodPreset : periodPreset // ignore: cast_nullable_to_non_nullable
as ReportPeriodPreset?,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ReportQuery,
  ));
}

/// Create a copy of ReportTemplate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportQueryCopyWith<$Res> get settings {
  
  return $ReportQueryCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}

/// @nodoc
mixin _$ReportTemplateDraft {

 String get name; bool get isShared; ReportPeriodPreset? get periodPreset; ReportQuery get settings;
/// Create a copy of ReportTemplateDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportTemplateDraftCopyWith<ReportTemplateDraft> get copyWith => _$ReportTemplateDraftCopyWithImpl<ReportTemplateDraft>(this as ReportTemplateDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportTemplateDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportTemplateDraft&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isShared, _this.isShared) || other.isShared == _this.isShared)&&(identical(other.periodPreset, _this.periodPreset) || other.periodPreset == _this.periodPreset)&&(identical(other.settings, _this.settings) || other.settings == _this.settings));
}


@override
int get hashCode {
  final _this = this as ReportTemplateDraft;
  return Object.hash(runtimeType,_this.name,_this.isShared,_this.periodPreset,_this.settings);
}

@override
String toString() {
  final _this = this as ReportTemplateDraft;
  return 'ReportTemplateDraft(name: ${_this.name}, isShared: ${_this.isShared}, periodPreset: ${_this.periodPreset}, settings: ${_this.settings})';
}


}

/// @nodoc
abstract mixin class $ReportTemplateDraftCopyWith<$Res>  {
  factory $ReportTemplateDraftCopyWith(ReportTemplateDraft value, $Res Function(ReportTemplateDraft) _then) = _$ReportTemplateDraftCopyWithImpl;
@useResult
$Res call({
 String name, bool isShared, ReportPeriodPreset? periodPreset, ReportQuery settings
});


$ReportQueryCopyWith<$Res> get settings;

}
/// @nodoc
class _$ReportTemplateDraftCopyWithImpl<$Res>
    implements $ReportTemplateDraftCopyWith<$Res> {
  _$ReportTemplateDraftCopyWithImpl(this._self, this._then);

  final ReportTemplateDraft _self;
  final $Res Function(ReportTemplateDraft) _then;

/// Create a copy of ReportTemplateDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? isShared = null,Object? periodPreset = freezed,Object? settings = null,}) {
  return _then(ReportTemplateDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isShared: null == isShared ? _self.isShared : isShared // ignore: cast_nullable_to_non_nullable
as bool,periodPreset: freezed == periodPreset ? _self.periodPreset : periodPreset // ignore: cast_nullable_to_non_nullable
as ReportPeriodPreset?,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ReportQuery,
  ));
}
/// Create a copy of ReportTemplateDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportQueryCopyWith<$Res> get settings {
  
  return $ReportQueryCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReportTemplateDraft].
extension ReportTemplateDraftPatterns on ReportTemplateDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportTemplateDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportTemplateDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportTemplateDraft value)  $default,){
final _that = this;
switch (_that) {
case _ReportTemplateDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportTemplateDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ReportTemplateDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  bool isShared,  ReportPeriodPreset? periodPreset,  ReportQuery settings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportTemplateDraft() when $default != null:
return $default(_that.name,_that.isShared,_that.periodPreset,_that.settings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  bool isShared,  ReportPeriodPreset? periodPreset,  ReportQuery settings)  $default,) {final _that = this;
switch (_that) {
case _ReportTemplateDraft():
return $default(_that.name,_that.isShared,_that.periodPreset,_that.settings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  bool isShared,  ReportPeriodPreset? periodPreset,  ReportQuery settings)?  $default,) {final _that = this;
switch (_that) {
case _ReportTemplateDraft() when $default != null:
return $default(_that.name,_that.isShared,_that.periodPreset,_that.settings);case _:
  return null;

}
}

}

/// @nodoc


class _ReportTemplateDraft extends ReportTemplateDraft {
  const _ReportTemplateDraft({required this.name, required this.isShared, required this.periodPreset, required this.settings}): super._();
  

@override final  String name;
@override final  bool isShared;
@override final  ReportPeriodPreset? periodPreset;
@override final  ReportQuery settings;

/// Create a copy of ReportTemplateDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportTemplateDraftCopyWith<_ReportTemplateDraft> get copyWith => __$ReportTemplateDraftCopyWithImpl<_ReportTemplateDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportTemplateDraft&&(identical(other.name, name) || other.name == name)&&(identical(other.isShared, isShared) || other.isShared == isShared)&&(identical(other.periodPreset, periodPreset) || other.periodPreset == periodPreset)&&(identical(other.settings, settings) || other.settings == settings));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,isShared,periodPreset,settings);
}

@override
String toString() {
    return 'ReportTemplateDraft(name: $name, isShared: $isShared, periodPreset: $periodPreset, settings: $settings)';
}


}

/// @nodoc
abstract mixin class _$ReportTemplateDraftCopyWith<$Res> implements $ReportTemplateDraftCopyWith<$Res> {
  factory _$ReportTemplateDraftCopyWith(_ReportTemplateDraft value, $Res Function(_ReportTemplateDraft) _then) = __$ReportTemplateDraftCopyWithImpl;
@override @useResult
$Res call({
 String name, bool isShared, ReportPeriodPreset? periodPreset, ReportQuery settings
});


@override $ReportQueryCopyWith<$Res> get settings;

}
/// @nodoc
class __$ReportTemplateDraftCopyWithImpl<$Res>
    implements _$ReportTemplateDraftCopyWith<$Res> {
  __$ReportTemplateDraftCopyWithImpl(this._self, this._then);

  final _ReportTemplateDraft _self;
  final $Res Function(_ReportTemplateDraft) _then;

/// Create a copy of ReportTemplateDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? isShared = null,Object? periodPreset = freezed,Object? settings = null,}) {
  return _then(_ReportTemplateDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isShared: null == isShared ? _self.isShared : isShared // ignore: cast_nullable_to_non_nullable
as bool,periodPreset: freezed == periodPreset ? _self.periodPreset : periodPreset // ignore: cast_nullable_to_non_nullable
as ReportPeriodPreset?,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ReportQuery,
  ));
}

/// Create a copy of ReportTemplateDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportQueryCopyWith<$Res> get settings {
  
  return $ReportQueryCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}

// dart format on
