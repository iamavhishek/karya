// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TaskFilter {

 String get text; Set<TaskType> get types; Set<TaskPriority> get priorities;/// Null in the set means unassigned.
 Set<int?> get assigneeIds; Set<int> get labelIds; int? get epicId;/// Open tasks that lack one of these.
 Set<TaskGap> get missing;
/// Create a copy of TaskFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskFilterCopyWith<TaskFilter> get copyWith => _$TaskFilterCopyWithImpl<TaskFilter>(this as TaskFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TaskFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskFilter&&(identical(other.text, _this.text) || other.text == _this.text)&&const DeepCollectionEquality().equals(other.types, _this.types)&&const DeepCollectionEquality().equals(other.priorities, _this.priorities)&&const DeepCollectionEquality().equals(other.assigneeIds, _this.assigneeIds)&&const DeepCollectionEquality().equals(other.labelIds, _this.labelIds)&&(identical(other.epicId, _this.epicId) || other.epicId == _this.epicId)&&const DeepCollectionEquality().equals(other.missing, _this.missing));
}


@override
int get hashCode {
  final _this = this as TaskFilter;
  return Object.hash(runtimeType,_this.text,const DeepCollectionEquality().hash(_this.types),const DeepCollectionEquality().hash(_this.priorities),const DeepCollectionEquality().hash(_this.assigneeIds),const DeepCollectionEquality().hash(_this.labelIds),_this.epicId,const DeepCollectionEquality().hash(_this.missing));
}

@override
String toString() {
  final _this = this as TaskFilter;
  return 'TaskFilter(text: ${_this.text}, types: ${_this.types}, priorities: ${_this.priorities}, assigneeIds: ${_this.assigneeIds}, labelIds: ${_this.labelIds}, epicId: ${_this.epicId}, missing: ${_this.missing})';
}


}

/// @nodoc
abstract mixin class $TaskFilterCopyWith<$Res>  {
  factory $TaskFilterCopyWith(TaskFilter value, $Res Function(TaskFilter) _then) = _$TaskFilterCopyWithImpl;
@useResult
$Res call({
 String text, Set<TaskType> types, Set<TaskPriority> priorities, Set<int?> assigneeIds, Set<int> labelIds, int? epicId, Set<TaskGap> missing
});




}
/// @nodoc
class _$TaskFilterCopyWithImpl<$Res>
    implements $TaskFilterCopyWith<$Res> {
  _$TaskFilterCopyWithImpl(this._self, this._then);

  final TaskFilter _self;
  final $Res Function(TaskFilter) _then;

/// Create a copy of TaskFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? types = null,Object? priorities = null,Object? assigneeIds = null,Object? labelIds = null,Object? epicId = freezed,Object? missing = null,}) {
  return _then(TaskFilter(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,types: null == types ? _self.types : types // ignore: cast_nullable_to_non_nullable
as Set<TaskType>,priorities: null == priorities ? _self.priorities : priorities // ignore: cast_nullable_to_non_nullable
as Set<TaskPriority>,assigneeIds: null == assigneeIds ? _self.assigneeIds : assigneeIds // ignore: cast_nullable_to_non_nullable
as Set<int?>,labelIds: null == labelIds ? _self.labelIds : labelIds // ignore: cast_nullable_to_non_nullable
as Set<int>,epicId: freezed == epicId ? _self.epicId : epicId // ignore: cast_nullable_to_non_nullable
as int?,missing: null == missing ? _self.missing : missing // ignore: cast_nullable_to_non_nullable
as Set<TaskGap>,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskFilter].
extension TaskFilterPatterns on TaskFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskFilter value)  $default,){
final _that = this;
switch (_that) {
case _TaskFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskFilter value)?  $default,){
final _that = this;
switch (_that) {
case _TaskFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  Set<TaskType> types,  Set<TaskPriority> priorities,  Set<int?> assigneeIds,  Set<int> labelIds,  int? epicId,  Set<TaskGap> missing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskFilter() when $default != null:
return $default(_that.text,_that.types,_that.priorities,_that.assigneeIds,_that.labelIds,_that.epicId,_that.missing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  Set<TaskType> types,  Set<TaskPriority> priorities,  Set<int?> assigneeIds,  Set<int> labelIds,  int? epicId,  Set<TaskGap> missing)  $default,) {final _that = this;
switch (_that) {
case _TaskFilter():
return $default(_that.text,_that.types,_that.priorities,_that.assigneeIds,_that.labelIds,_that.epicId,_that.missing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  Set<TaskType> types,  Set<TaskPriority> priorities,  Set<int?> assigneeIds,  Set<int> labelIds,  int? epicId,  Set<TaskGap> missing)?  $default,) {final _that = this;
switch (_that) {
case _TaskFilter() when $default != null:
return $default(_that.text,_that.types,_that.priorities,_that.assigneeIds,_that.labelIds,_that.epicId,_that.missing);case _:
  return null;

}
}

}

/// @nodoc


class _TaskFilter extends TaskFilter {
  const _TaskFilter({this.text = '',  Set<TaskType> types = const <TaskType>{},  Set<TaskPriority> priorities = const <TaskPriority>{},  Set<int?> assigneeIds = const <int?>{},  Set<int> labelIds = const <int>{}, this.epicId,  Set<TaskGap> missing = const <TaskGap>{}}): _types = types,_priorities = priorities,_assigneeIds = assigneeIds,_labelIds = labelIds,_missing = missing,super._();
  

@override@JsonKey() final  String text;
 final  Set<TaskType> _types;
@override@JsonKey() Set<TaskType> get types {
  if (_types is EqualUnmodifiableSetView) return _types;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_types);
}

 final  Set<TaskPriority> _priorities;
@override@JsonKey() Set<TaskPriority> get priorities {
  if (_priorities is EqualUnmodifiableSetView) return _priorities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_priorities);
}

/// Null in the set means unassigned.
 final  Set<int?> _assigneeIds;
/// Null in the set means unassigned.
@override@JsonKey() Set<int?> get assigneeIds {
  if (_assigneeIds is EqualUnmodifiableSetView) return _assigneeIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_assigneeIds);
}

 final  Set<int> _labelIds;
@override@JsonKey() Set<int> get labelIds {
  if (_labelIds is EqualUnmodifiableSetView) return _labelIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_labelIds);
}

@override final  int? epicId;
/// Open tasks that lack one of these.
 final  Set<TaskGap> _missing;
/// Open tasks that lack one of these.
@override@JsonKey() Set<TaskGap> get missing {
  if (_missing is EqualUnmodifiableSetView) return _missing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_missing);
}


/// Create a copy of TaskFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskFilterCopyWith<_TaskFilter> get copyWith => __$TaskFilterCopyWithImpl<_TaskFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskFilter&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.types, _types)&&const DeepCollectionEquality().equals(other.priorities, _priorities)&&const DeepCollectionEquality().equals(other.assigneeIds, _assigneeIds)&&const DeepCollectionEquality().equals(other.labelIds, _labelIds)&&(identical(other.epicId, epicId) || other.epicId == epicId)&&const DeepCollectionEquality().equals(other.missing, _missing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,const DeepCollectionEquality().hash(_types),const DeepCollectionEquality().hash(_priorities),const DeepCollectionEquality().hash(_assigneeIds),const DeepCollectionEquality().hash(_labelIds),epicId,const DeepCollectionEquality().hash(_missing));
}

@override
String toString() {
    return 'TaskFilter(text: $text, types: $types, priorities: $priorities, assigneeIds: $assigneeIds, labelIds: $labelIds, epicId: $epicId, missing: $missing)';
}


}

/// @nodoc
abstract mixin class _$TaskFilterCopyWith<$Res> implements $TaskFilterCopyWith<$Res> {
  factory _$TaskFilterCopyWith(_TaskFilter value, $Res Function(_TaskFilter) _then) = __$TaskFilterCopyWithImpl;
@override @useResult
$Res call({
 String text, Set<TaskType> types, Set<TaskPriority> priorities, Set<int?> assigneeIds, Set<int> labelIds, int? epicId, Set<TaskGap> missing
});




}
/// @nodoc
class __$TaskFilterCopyWithImpl<$Res>
    implements _$TaskFilterCopyWith<$Res> {
  __$TaskFilterCopyWithImpl(this._self, this._then);

  final _TaskFilter _self;
  final $Res Function(_TaskFilter) _then;

/// Create a copy of TaskFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? types = null,Object? priorities = null,Object? assigneeIds = null,Object? labelIds = null,Object? epicId = freezed,Object? missing = null,}) {
  return _then(_TaskFilter(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,types: null == types ? _self._types : types // ignore: cast_nullable_to_non_nullable
as Set<TaskType>,priorities: null == priorities ? _self._priorities : priorities // ignore: cast_nullable_to_non_nullable
as Set<TaskPriority>,assigneeIds: null == assigneeIds ? _self._assigneeIds : assigneeIds // ignore: cast_nullable_to_non_nullable
as Set<int?>,labelIds: null == labelIds ? _self._labelIds : labelIds // ignore: cast_nullable_to_non_nullable
as Set<int>,epicId: freezed == epicId ? _self.epicId : epicId // ignore: cast_nullable_to_non_nullable
as int?,missing: null == missing ? _self._missing : missing // ignore: cast_nullable_to_non_nullable
as Set<TaskGap>,
  ));
}


}

// dart format on
