// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sprint.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Sprint {

 int get id; int get projectId; String get name; String get goal; SprintState get state; DateTime? get startDate; DateTime? get endDate; DateTime? get completedAt; DateTime get createdAt;
/// Create a copy of Sprint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SprintCopyWith<Sprint> get copyWith => _$SprintCopyWithImpl<Sprint>(this as Sprint, _$identity);

  /// Serializes this Sprint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Sprint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Sprint&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Sprint;
  return Object.hash(runtimeType,_this.id,_this.projectId,_this.name,_this.goal,_this.state,_this.startDate,_this.endDate,_this.completedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as Sprint;
  return 'Sprint(id: ${_this.id}, projectId: ${_this.projectId}, name: ${_this.name}, goal: ${_this.goal}, state: ${_this.state}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, completedAt: ${_this.completedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $SprintCopyWith<$Res>  {
  factory $SprintCopyWith(Sprint value, $Res Function(Sprint) _then) = _$SprintCopyWithImpl;
@useResult
$Res call({
 int id, int projectId, String name, String goal, SprintState state, DateTime? startDate, DateTime? endDate, DateTime? completedAt, DateTime createdAt
});




}
/// @nodoc
class _$SprintCopyWithImpl<$Res>
    implements $SprintCopyWith<$Res> {
  _$SprintCopyWithImpl(this._self, this._then);

  final Sprint _self;
  final $Res Function(Sprint) _then;

/// Create a copy of Sprint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? projectId = null,Object? name = null,Object? goal = null,Object? state = null,Object? startDate = freezed,Object? endDate = freezed,Object? completedAt = freezed,Object? createdAt = null,}) {
  return _then(Sprint(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as SprintState,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Sprint].
extension SprintPatterns on Sprint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Sprint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Sprint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Sprint value)  $default,){
final _that = this;
switch (_that) {
case _Sprint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Sprint value)?  $default,){
final _that = this;
switch (_that) {
case _Sprint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int projectId,  String name,  String goal,  SprintState state,  DateTime? startDate,  DateTime? endDate,  DateTime? completedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Sprint() when $default != null:
return $default(_that.id,_that.projectId,_that.name,_that.goal,_that.state,_that.startDate,_that.endDate,_that.completedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int projectId,  String name,  String goal,  SprintState state,  DateTime? startDate,  DateTime? endDate,  DateTime? completedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Sprint():
return $default(_that.id,_that.projectId,_that.name,_that.goal,_that.state,_that.startDate,_that.endDate,_that.completedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int projectId,  String name,  String goal,  SprintState state,  DateTime? startDate,  DateTime? endDate,  DateTime? completedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Sprint() when $default != null:
return $default(_that.id,_that.projectId,_that.name,_that.goal,_that.state,_that.startDate,_that.endDate,_that.completedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Sprint implements Sprint {
  const _Sprint({required this.id, required this.projectId, required this.name, this.goal = '', this.state = SprintState.planned, this.startDate, this.endDate, this.completedAt, required this.createdAt});
  factory _Sprint.fromJson(Map<String, dynamic> json) => _$SprintFromJson(json);

@override final  int id;
@override final  int projectId;
@override final  String name;
@override@JsonKey() final  String goal;
@override@JsonKey() final  SprintState state;
@override final  DateTime? startDate;
@override final  DateTime? endDate;
@override final  DateTime? completedAt;
@override final  DateTime createdAt;

/// Create a copy of Sprint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SprintCopyWith<_Sprint> get copyWith => __$SprintCopyWithImpl<_Sprint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SprintToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Sprint&&(identical(other.id, id) || other.id == id)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.name, name) || other.name == name)&&(identical(other.goal, goal) || other.goal == goal)&&(identical(other.state, state) || other.state == state)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,projectId,name,goal,state,startDate,endDate,completedAt,createdAt);
}

@override
String toString() {
    return 'Sprint(id: $id, projectId: $projectId, name: $name, goal: $goal, state: $state, startDate: $startDate, endDate: $endDate, completedAt: $completedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$SprintCopyWith<$Res> implements $SprintCopyWith<$Res> {
  factory _$SprintCopyWith(_Sprint value, $Res Function(_Sprint) _then) = __$SprintCopyWithImpl;
@override @useResult
$Res call({
 int id, int projectId, String name, String goal, SprintState state, DateTime? startDate, DateTime? endDate, DateTime? completedAt, DateTime createdAt
});




}
/// @nodoc
class __$SprintCopyWithImpl<$Res>
    implements _$SprintCopyWith<$Res> {
  __$SprintCopyWithImpl(this._self, this._then);

  final _Sprint _self;
  final $Res Function(_Sprint) _then;

/// Create a copy of Sprint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? projectId = null,Object? name = null,Object? goal = null,Object? state = null,Object? startDate = freezed,Object? endDate = freezed,Object? completedAt = freezed,Object? createdAt = null,}) {
  return _then(_Sprint(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,goal: null == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as SprintState,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
