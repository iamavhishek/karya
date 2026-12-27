// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_comment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskComment {

 int get id; int get taskId; String get body; String get bodyText; Member? get author;/// Agent that wrote it; null for a person.
 String? get agent; DateTime get createdAt; DateTime? get updatedAt;
/// Create a copy of TaskComment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskCommentCopyWith<TaskComment> get copyWith => _$TaskCommentCopyWithImpl<TaskComment>(this as TaskComment, _$identity);

  /// Serializes this TaskComment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskComment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskComment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.bodyText, _this.bodyText) || other.bodyText == _this.bodyText)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.agent, _this.agent) || other.agent == _this.agent)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskComment;
  return Object.hash(runtimeType,_this.id,_this.taskId,_this.body,_this.bodyText,_this.author,_this.agent,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as TaskComment;
  return 'TaskComment(id: ${_this.id}, taskId: ${_this.taskId}, body: ${_this.body}, bodyText: ${_this.bodyText}, author: ${_this.author}, agent: ${_this.agent}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TaskCommentCopyWith<$Res>  {
  factory $TaskCommentCopyWith(TaskComment value, $Res Function(TaskComment) _then) = _$TaskCommentCopyWithImpl;
@useResult
$Res call({
 int id, int taskId, String body, String bodyText, Member? author, String? agent, DateTime createdAt, DateTime? updatedAt
});


$MemberCopyWith<$Res>? get author;

}
/// @nodoc
class _$TaskCommentCopyWithImpl<$Res>
    implements $TaskCommentCopyWith<$Res> {
  _$TaskCommentCopyWithImpl(this._self, this._then);

  final TaskComment _self;
  final $Res Function(TaskComment) _then;

/// Create a copy of TaskComment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? taskId = null,Object? body = null,Object? bodyText = null,Object? author = freezed,Object? agent = freezed,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(TaskComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as int,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,bodyText: null == bodyText ? _self.bodyText : bodyText // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as Member?,agent: freezed == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of TaskComment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberCopyWith<$Res>? get author {
    if (_self.author == null) {
    return null;
  }

  return $MemberCopyWith<$Res>(_self.author!, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// Adds pattern-matching-related methods to [TaskComment].
extension TaskCommentPatterns on TaskComment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskComment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskComment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskComment value)  $default,){
final _that = this;
switch (_that) {
case _TaskComment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskComment value)?  $default,){
final _that = this;
switch (_that) {
case _TaskComment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int taskId,  String body,  String bodyText,  Member? author,  String? agent,  DateTime createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskComment() when $default != null:
return $default(_that.id,_that.taskId,_that.body,_that.bodyText,_that.author,_that.agent,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int taskId,  String body,  String bodyText,  Member? author,  String? agent,  DateTime createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TaskComment():
return $default(_that.id,_that.taskId,_that.body,_that.bodyText,_that.author,_that.agent,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int taskId,  String body,  String bodyText,  Member? author,  String? agent,  DateTime createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskComment() when $default != null:
return $default(_that.id,_that.taskId,_that.body,_that.bodyText,_that.author,_that.agent,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskComment implements TaskComment {
  const _TaskComment({required this.id, required this.taskId, required this.body, required this.bodyText, this.author, this.agent, required this.createdAt, this.updatedAt});
  factory _TaskComment.fromJson(Map<String, dynamic> json) => _$TaskCommentFromJson(json);

@override final  int id;
@override final  int taskId;
@override final  String body;
@override final  String bodyText;
@override final  Member? author;
/// Agent that wrote it; null for a person.
@override final  String? agent;
@override final  DateTime createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of TaskComment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskCommentCopyWith<_TaskComment> get copyWith => __$TaskCommentCopyWithImpl<_TaskComment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskCommentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskComment&&(identical(other.id, id) || other.id == id)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.body, body) || other.body == body)&&(identical(other.bodyText, bodyText) || other.bodyText == bodyText)&&(identical(other.author, author) || other.author == author)&&(identical(other.agent, agent) || other.agent == agent)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,taskId,body,bodyText,author,agent,createdAt,updatedAt);
}

@override
String toString() {
    return 'TaskComment(id: $id, taskId: $taskId, body: $body, bodyText: $bodyText, author: $author, agent: $agent, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TaskCommentCopyWith<$Res> implements $TaskCommentCopyWith<$Res> {
  factory _$TaskCommentCopyWith(_TaskComment value, $Res Function(_TaskComment) _then) = __$TaskCommentCopyWithImpl;
@override @useResult
$Res call({
 int id, int taskId, String body, String bodyText, Member? author, String? agent, DateTime createdAt, DateTime? updatedAt
});


@override $MemberCopyWith<$Res>? get author;

}
/// @nodoc
class __$TaskCommentCopyWithImpl<$Res>
    implements _$TaskCommentCopyWith<$Res> {
  __$TaskCommentCopyWithImpl(this._self, this._then);

  final _TaskComment _self;
  final $Res Function(_TaskComment) _then;

/// Create a copy of TaskComment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? taskId = null,Object? body = null,Object? bodyText = null,Object? author = freezed,Object? agent = freezed,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_TaskComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as int,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,bodyText: null == bodyText ? _self.bodyText : bodyText // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as Member?,agent: freezed == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of TaskComment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberCopyWith<$Res>? get author {
    if (_self.author == null) {
    return null;
  }

  return $MemberCopyWith<$Res>(_self.author!, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}

// dart format on
