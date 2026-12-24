// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportQuery {

/// A [ReportPeriodType.range] period, both days included.
 DateTime? get from; DateTime? get to;/// A [ReportPeriodType.month] period (its first day).
 DateTime? get month;/// A [ReportPeriodType.months] period (first days).
 DateTime? get fromMonth; DateTime? get toMonth;/// Filter key -> JSON value: a value, a list, a bool, `{from, to}`, `{min, max}` or a string.
 Map<String, Object?> get filters;/// A grouping key; `null` is the detailed list.
 String? get groupBy;/// The picked columns in the catalog's order; `null` is the report's own set.
 List<String>? get columns;/// `null` is the report's own order.
 ReportSort? get sort;
/// Create a copy of ReportQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportQueryCopyWith<ReportQuery> get copyWith => _$ReportQueryCopyWithImpl<ReportQuery>(this as ReportQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportQuery&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.fromMonth, _this.fromMonth) || other.fromMonth == _this.fromMonth)&&(identical(other.toMonth, _this.toMonth) || other.toMonth == _this.toMonth)&&const DeepCollectionEquality().equals(other.filters, _this.filters)&&(identical(other.groupBy, _this.groupBy) || other.groupBy == _this.groupBy)&&const DeepCollectionEquality().equals(other.columns, _this.columns)&&(identical(other.sort, _this.sort) || other.sort == _this.sort));
}


@override
int get hashCode {
  final _this = this as ReportQuery;
  return Object.hash(runtimeType,_this.from,_this.to,_this.month,_this.fromMonth,_this.toMonth,const DeepCollectionEquality().hash(_this.filters),_this.groupBy,const DeepCollectionEquality().hash(_this.columns),_this.sort);
}

@override
String toString() {
  final _this = this as ReportQuery;
  return 'ReportQuery(from: ${_this.from}, to: ${_this.to}, month: ${_this.month}, fromMonth: ${_this.fromMonth}, toMonth: ${_this.toMonth}, filters: ${_this.filters}, groupBy: ${_this.groupBy}, columns: ${_this.columns}, sort: ${_this.sort})';
}


}

/// @nodoc
abstract mixin class $ReportQueryCopyWith<$Res>  {
  factory $ReportQueryCopyWith(ReportQuery value, $Res Function(ReportQuery) _then) = _$ReportQueryCopyWithImpl;
@useResult
$Res call({
 DateTime? from, DateTime? to, DateTime? month, DateTime? fromMonth, DateTime? toMonth, Map<String, Object?> filters, String? groupBy, List<String>? columns, ReportSort? sort
});


$ReportSortCopyWith<$Res>? get sort;

}
/// @nodoc
class _$ReportQueryCopyWithImpl<$Res>
    implements $ReportQueryCopyWith<$Res> {
  _$ReportQueryCopyWithImpl(this._self, this._then);

  final ReportQuery _self;
  final $Res Function(ReportQuery) _then;

/// Create a copy of ReportQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = freezed,Object? to = freezed,Object? month = freezed,Object? fromMonth = freezed,Object? toMonth = freezed,Object? filters = null,Object? groupBy = freezed,Object? columns = freezed,Object? sort = freezed,}) {
  return _then(ReportQuery(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime?,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime?,fromMonth: freezed == fromMonth ? _self.fromMonth : fromMonth // ignore: cast_nullable_to_non_nullable
as DateTime?,toMonth: freezed == toMonth ? _self.toMonth : toMonth // ignore: cast_nullable_to_non_nullable
as DateTime?,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,groupBy: freezed == groupBy ? _self.groupBy : groupBy // ignore: cast_nullable_to_non_nullable
as String?,columns: freezed == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as List<String>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as ReportSort?,
  ));
}
/// Create a copy of ReportQuery
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportSortCopyWith<$Res>? get sort {
    if (_self.sort == null) {
    return null;
  }

  return $ReportSortCopyWith<$Res>(_self.sort!, (value) {
    return _then(_self.copyWith(sort: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReportQuery].
extension ReportQueryPatterns on ReportQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportQuery value)  $default,){
final _that = this;
switch (_that) {
case _ReportQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportQuery value)?  $default,){
final _that = this;
switch (_that) {
case _ReportQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime? from,  DateTime? to,  DateTime? month,  DateTime? fromMonth,  DateTime? toMonth,  Map<String, Object?> filters,  String? groupBy,  List<String>? columns,  ReportSort? sort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportQuery() when $default != null:
return $default(_that.from,_that.to,_that.month,_that.fromMonth,_that.toMonth,_that.filters,_that.groupBy,_that.columns,_that.sort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime? from,  DateTime? to,  DateTime? month,  DateTime? fromMonth,  DateTime? toMonth,  Map<String, Object?> filters,  String? groupBy,  List<String>? columns,  ReportSort? sort)  $default,) {final _that = this;
switch (_that) {
case _ReportQuery():
return $default(_that.from,_that.to,_that.month,_that.fromMonth,_that.toMonth,_that.filters,_that.groupBy,_that.columns,_that.sort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime? from,  DateTime? to,  DateTime? month,  DateTime? fromMonth,  DateTime? toMonth,  Map<String, Object?> filters,  String? groupBy,  List<String>? columns,  ReportSort? sort)?  $default,) {final _that = this;
switch (_that) {
case _ReportQuery() when $default != null:
return $default(_that.from,_that.to,_that.month,_that.fromMonth,_that.toMonth,_that.filters,_that.groupBy,_that.columns,_that.sort);case _:
  return null;

}
}

}

/// @nodoc


class _ReportQuery extends ReportQuery {
  const _ReportQuery({this.from, this.to, this.month, this.fromMonth, this.toMonth,  Map<String, Object?> filters = const <String, Object?>{}, this.groupBy,  List<String>? columns, this.sort}): _filters = filters,_columns = columns,super._();
  

/// A [ReportPeriodType.range] period, both days included.
@override final  DateTime? from;
@override final  DateTime? to;
/// A [ReportPeriodType.month] period (its first day).
@override final  DateTime? month;
/// A [ReportPeriodType.months] period (first days).
@override final  DateTime? fromMonth;
@override final  DateTime? toMonth;
/// Filter key -> JSON value: a value, a list, a bool, `{from, to}`, `{min, max}` or a string.
 final  Map<String, Object?> _filters;
/// Filter key -> JSON value: a value, a list, a bool, `{from, to}`, `{min, max}` or a string.
@override@JsonKey() Map<String, Object?> get filters {
  if (_filters is EqualUnmodifiableMapView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_filters);
}

/// A grouping key; `null` is the detailed list.
@override final  String? groupBy;
/// The picked columns in the catalog's order; `null` is the report's own set.
 final  List<String>? _columns;
/// The picked columns in the catalog's order; `null` is the report's own set.
@override List<String>? get columns {
  final value = _columns;
  if (value == null) return null;
  if (_columns is EqualUnmodifiableListView) return _columns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// `null` is the report's own order.
@override final  ReportSort? sort;

/// Create a copy of ReportQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportQueryCopyWith<_ReportQuery> get copyWith => __$ReportQueryCopyWithImpl<_ReportQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportQuery&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.month, month) || other.month == month)&&(identical(other.fromMonth, fromMonth) || other.fromMonth == fromMonth)&&(identical(other.toMonth, toMonth) || other.toMonth == toMonth)&&const DeepCollectionEquality().equals(other.filters, _filters)&&(identical(other.groupBy, groupBy) || other.groupBy == groupBy)&&const DeepCollectionEquality().equals(other.columns, _columns)&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode {
    return Object.hash(runtimeType,from,to,month,fromMonth,toMonth,const DeepCollectionEquality().hash(_filters),groupBy,const DeepCollectionEquality().hash(_columns),sort);
}

@override
String toString() {
    return 'ReportQuery(from: $from, to: $to, month: $month, fromMonth: $fromMonth, toMonth: $toMonth, filters: $filters, groupBy: $groupBy, columns: $columns, sort: $sort)';
}


}

/// @nodoc
abstract mixin class _$ReportQueryCopyWith<$Res> implements $ReportQueryCopyWith<$Res> {
  factory _$ReportQueryCopyWith(_ReportQuery value, $Res Function(_ReportQuery) _then) = __$ReportQueryCopyWithImpl;
@override @useResult
$Res call({
 DateTime? from, DateTime? to, DateTime? month, DateTime? fromMonth, DateTime? toMonth, Map<String, Object?> filters, String? groupBy, List<String>? columns, ReportSort? sort
});


@override $ReportSortCopyWith<$Res>? get sort;

}
/// @nodoc
class __$ReportQueryCopyWithImpl<$Res>
    implements _$ReportQueryCopyWith<$Res> {
  __$ReportQueryCopyWithImpl(this._self, this._then);

  final _ReportQuery _self;
  final $Res Function(_ReportQuery) _then;

/// Create a copy of ReportQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = freezed,Object? to = freezed,Object? month = freezed,Object? fromMonth = freezed,Object? toMonth = freezed,Object? filters = null,Object? groupBy = freezed,Object? columns = freezed,Object? sort = freezed,}) {
  return _then(_ReportQuery(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime?,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime?,fromMonth: freezed == fromMonth ? _self.fromMonth : fromMonth // ignore: cast_nullable_to_non_nullable
as DateTime?,toMonth: freezed == toMonth ? _self.toMonth : toMonth // ignore: cast_nullable_to_non_nullable
as DateTime?,filters: null == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,groupBy: freezed == groupBy ? _self.groupBy : groupBy // ignore: cast_nullable_to_non_nullable
as String?,columns: freezed == columns ? _self._columns : columns // ignore: cast_nullable_to_non_nullable
as List<String>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as ReportSort?,
  ));
}

/// Create a copy of ReportQuery
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportSortCopyWith<$Res>? get sort {
    if (_self.sort == null) {
    return null;
  }

  return $ReportSortCopyWith<$Res>(_self.sort!, (value) {
    return _then(_self.copyWith(sort: value));
  });
}
}

/// @nodoc
mixin _$ReportLink {

 String get reportKey; ReportQuery get query;
/// Create a copy of ReportLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportLinkCopyWith<ReportLink> get copyWith => _$ReportLinkCopyWithImpl<ReportLink>(this as ReportLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportLink&&(identical(other.reportKey, _this.reportKey) || other.reportKey == _this.reportKey)&&(identical(other.query, _this.query) || other.query == _this.query));
}


@override
int get hashCode {
  final _this = this as ReportLink;
  return Object.hash(runtimeType,_this.reportKey,_this.query);
}

@override
String toString() {
  final _this = this as ReportLink;
  return 'ReportLink(reportKey: ${_this.reportKey}, query: ${_this.query})';
}


}

/// @nodoc
abstract mixin class $ReportLinkCopyWith<$Res>  {
  factory $ReportLinkCopyWith(ReportLink value, $Res Function(ReportLink) _then) = _$ReportLinkCopyWithImpl;
@useResult
$Res call({
 String reportKey, ReportQuery query
});


$ReportQueryCopyWith<$Res> get query;

}
/// @nodoc
class _$ReportLinkCopyWithImpl<$Res>
    implements $ReportLinkCopyWith<$Res> {
  _$ReportLinkCopyWithImpl(this._self, this._then);

  final ReportLink _self;
  final $Res Function(ReportLink) _then;

/// Create a copy of ReportLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reportKey = null,Object? query = null,}) {
  return _then(ReportLink(
null == reportKey ? _self.reportKey : reportKey // ignore: cast_nullable_to_non_nullable
as String,null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as ReportQuery,
  ));
}
/// Create a copy of ReportLink
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportQueryCopyWith<$Res> get query {
  
  return $ReportQueryCopyWith<$Res>(_self.query, (value) {
    return _then(_self.copyWith(query: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReportLink].
extension ReportLinkPatterns on ReportLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportLink value)  $default,){
final _that = this;
switch (_that) {
case _ReportLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportLink value)?  $default,){
final _that = this;
switch (_that) {
case _ReportLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reportKey,  ReportQuery query)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportLink() when $default != null:
return $default(_that.reportKey,_that.query);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reportKey,  ReportQuery query)  $default,) {final _that = this;
switch (_that) {
case _ReportLink():
return $default(_that.reportKey,_that.query);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reportKey,  ReportQuery query)?  $default,) {final _that = this;
switch (_that) {
case _ReportLink() when $default != null:
return $default(_that.reportKey,_that.query);case _:
  return null;

}
}

}

/// @nodoc


class _ReportLink implements ReportLink {
  const _ReportLink(this.reportKey, [this.query = const ReportQuery()]);
  

@override final  String reportKey;
@override@JsonKey() final  ReportQuery query;

/// Create a copy of ReportLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportLinkCopyWith<_ReportLink> get copyWith => __$ReportLinkCopyWithImpl<_ReportLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportLink&&(identical(other.reportKey, reportKey) || other.reportKey == reportKey)&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reportKey,query);
}

@override
String toString() {
    return 'ReportLink(reportKey: $reportKey, query: $query)';
}


}

/// @nodoc
abstract mixin class _$ReportLinkCopyWith<$Res> implements $ReportLinkCopyWith<$Res> {
  factory _$ReportLinkCopyWith(_ReportLink value, $Res Function(_ReportLink) _then) = __$ReportLinkCopyWithImpl;
@override @useResult
$Res call({
 String reportKey, ReportQuery query
});


@override $ReportQueryCopyWith<$Res> get query;

}
/// @nodoc
class __$ReportLinkCopyWithImpl<$Res>
    implements _$ReportLinkCopyWith<$Res> {
  __$ReportLinkCopyWithImpl(this._self, this._then);

  final _ReportLink _self;
  final $Res Function(_ReportLink) _then;

/// Create a copy of ReportLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reportKey = null,Object? query = null,}) {
  return _then(_ReportLink(
null == reportKey ? _self.reportKey : reportKey // ignore: cast_nullable_to_non_nullable
as String,null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as ReportQuery,
  ));
}

/// Create a copy of ReportLink
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportQueryCopyWith<$Res> get query {
  
  return $ReportQueryCopyWith<$Res>(_self.query, (value) {
    return _then(_self.copyWith(query: value));
  });
}
}

// dart format on
