// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'proposal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Proposal {

 int get id; int get projectId; String get projectName;/// Name the agent gave itself.
 String get agent; String get summary; ProposalStatus get status; DateTime get createdAt; DateTime? get decidedAt; List<ProposedChange> get changes;
/// Create a copy of Proposal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposalCopyWith<Proposal> get copyWith => _$ProposalCopyWithImpl<Proposal>(this as Proposal, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Proposal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Proposal&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.projectName, _this.projectName) || other.projectName == _this.projectName)&&(identical(other.agent, _this.agent) || other.agent == _this.agent)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt)&&const DeepCollectionEquality().equals(other.changes, _this.changes));
}


@override
int get hashCode {
  final _this = this as Proposal;
  return Object.hash(runtimeType,_this.id,_this.projectId,_this.projectName,_this.agent,_this.summary,_this.status,_this.createdAt,_this.decidedAt,const DeepCollectionEquality().hash(_this.changes));
}

@override
String toString() {
  final _this = this as Proposal;
  return 'Proposal(id: ${_this.id}, projectId: ${_this.projectId}, projectName: ${_this.projectName}, agent: ${_this.agent}, summary: ${_this.summary}, status: ${_this.status}, createdAt: ${_this.createdAt}, decidedAt: ${_this.decidedAt}, changes: ${_this.changes})';
}


}

/// @nodoc
abstract mixin class $ProposalCopyWith<$Res>  {
  factory $ProposalCopyWith(Proposal value, $Res Function(Proposal) _then) = _$ProposalCopyWithImpl;
@useResult
$Res call({
 int id, int projectId, String projectName, String agent, String summary, ProposalStatus status, DateTime createdAt, DateTime? decidedAt, List<ProposedChange> changes
});




}
/// @nodoc
class _$ProposalCopyWithImpl<$Res>
    implements $ProposalCopyWith<$Res> {
  _$ProposalCopyWithImpl(this._self, this._then);

  final Proposal _self;
  final $Res Function(Proposal) _then;

/// Create a copy of Proposal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? projectId = null,Object? projectName = null,Object? agent = null,Object? summary = null,Object? status = null,Object? createdAt = null,Object? decidedAt = freezed,Object? changes = null,}) {
  return _then(Proposal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,projectName: null == projectName ? _self.projectName : projectName // ignore: cast_nullable_to_non_nullable
as String,agent: null == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProposalStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,changes: null == changes ? _self.changes : changes // ignore: cast_nullable_to_non_nullable
as List<ProposedChange>,
  ));
}

}


/// Adds pattern-matching-related methods to [Proposal].
extension ProposalPatterns on Proposal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Proposal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Proposal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Proposal value)  $default,){
final _that = this;
switch (_that) {
case _Proposal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Proposal value)?  $default,){
final _that = this;
switch (_that) {
case _Proposal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int projectId,  String projectName,  String agent,  String summary,  ProposalStatus status,  DateTime createdAt,  DateTime? decidedAt,  List<ProposedChange> changes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Proposal() when $default != null:
return $default(_that.id,_that.projectId,_that.projectName,_that.agent,_that.summary,_that.status,_that.createdAt,_that.decidedAt,_that.changes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int projectId,  String projectName,  String agent,  String summary,  ProposalStatus status,  DateTime createdAt,  DateTime? decidedAt,  List<ProposedChange> changes)  $default,) {final _that = this;
switch (_that) {
case _Proposal():
return $default(_that.id,_that.projectId,_that.projectName,_that.agent,_that.summary,_that.status,_that.createdAt,_that.decidedAt,_that.changes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int projectId,  String projectName,  String agent,  String summary,  ProposalStatus status,  DateTime createdAt,  DateTime? decidedAt,  List<ProposedChange> changes)?  $default,) {final _that = this;
switch (_that) {
case _Proposal() when $default != null:
return $default(_that.id,_that.projectId,_that.projectName,_that.agent,_that.summary,_that.status,_that.createdAt,_that.decidedAt,_that.changes);case _:
  return null;

}
}

}

/// @nodoc


class _Proposal implements Proposal {
  const _Proposal({required this.id, required this.projectId, required this.projectName, required this.agent, required this.summary, required this.status, required this.createdAt, this.decidedAt, required  List<ProposedChange> changes}): _changes = changes;
  

@override final  int id;
@override final  int projectId;
@override final  String projectName;
/// Name the agent gave itself.
@override final  String agent;
@override final  String summary;
@override final  ProposalStatus status;
@override final  DateTime createdAt;
@override final  DateTime? decidedAt;
 final  List<ProposedChange> _changes;
@override List<ProposedChange> get changes {
  if (_changes is EqualUnmodifiableListView) return _changes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_changes);
}


/// Create a copy of Proposal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposalCopyWith<_Proposal> get copyWith => __$ProposalCopyWithImpl<_Proposal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Proposal&&(identical(other.id, id) || other.id == id)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.projectName, projectName) || other.projectName == projectName)&&(identical(other.agent, agent) || other.agent == agent)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt)&&const DeepCollectionEquality().equals(other.changes, _changes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,projectId,projectName,agent,summary,status,createdAt,decidedAt,const DeepCollectionEquality().hash(_changes));
}

@override
String toString() {
    return 'Proposal(id: $id, projectId: $projectId, projectName: $projectName, agent: $agent, summary: $summary, status: $status, createdAt: $createdAt, decidedAt: $decidedAt, changes: $changes)';
}


}

/// @nodoc
abstract mixin class _$ProposalCopyWith<$Res> implements $ProposalCopyWith<$Res> {
  factory _$ProposalCopyWith(_Proposal value, $Res Function(_Proposal) _then) = __$ProposalCopyWithImpl;
@override @useResult
$Res call({
 int id, int projectId, String projectName, String agent, String summary, ProposalStatus status, DateTime createdAt, DateTime? decidedAt, List<ProposedChange> changes
});




}
/// @nodoc
class __$ProposalCopyWithImpl<$Res>
    implements _$ProposalCopyWith<$Res> {
  __$ProposalCopyWithImpl(this._self, this._then);

  final _Proposal _self;
  final $Res Function(_Proposal) _then;

/// Create a copy of Proposal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? projectId = null,Object? projectName = null,Object? agent = null,Object? summary = null,Object? status = null,Object? createdAt = null,Object? decidedAt = freezed,Object? changes = null,}) {
  return _then(_Proposal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,projectName: null == projectName ? _self.projectName : projectName // ignore: cast_nullable_to_non_nullable
as String,agent: null == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProposalStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,changes: null == changes ? _self._changes : changes // ignore: cast_nullable_to_non_nullable
as List<ProposedChange>,
  ));
}


}

/// @nodoc
mixin _$ProposedChange {

 int get id; ProposalAction get action;/// Task it changes; null for a new task or one that was deleted.
 int? get taskId;/// Key of that task, such as "APP-3".
 String? get taskKey;/// Title of the new or changed task.
 String get title; TaskType? get type;/// Column the task would be in, when it is new or moves.
 int? get columnId;/// Sprint the task would be in.
 int? get sprintId; List<FieldChange> get fields;/// Another change this one needs, such as the task a subtask belongs to.
 int? get dependsOn;/// Whether it was part of what the user accepted; null while pending.
 bool? get accepted;
/// Create a copy of ProposedChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposedChangeCopyWith<ProposedChange> get copyWith => _$ProposedChangeCopyWithImpl<ProposedChange>(this as ProposedChange, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProposedChange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposedChange&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.taskKey, _this.taskKey) || other.taskKey == _this.taskKey)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.columnId, _this.columnId) || other.columnId == _this.columnId)&&(identical(other.sprintId, _this.sprintId) || other.sprintId == _this.sprintId)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&(identical(other.dependsOn, _this.dependsOn) || other.dependsOn == _this.dependsOn)&&(identical(other.accepted, _this.accepted) || other.accepted == _this.accepted));
}


@override
int get hashCode {
  final _this = this as ProposedChange;
  return Object.hash(runtimeType,_this.id,_this.action,_this.taskId,_this.taskKey,_this.title,_this.type,_this.columnId,_this.sprintId,const DeepCollectionEquality().hash(_this.fields),_this.dependsOn,_this.accepted);
}

@override
String toString() {
  final _this = this as ProposedChange;
  return 'ProposedChange(id: ${_this.id}, action: ${_this.action}, taskId: ${_this.taskId}, taskKey: ${_this.taskKey}, title: ${_this.title}, type: ${_this.type}, columnId: ${_this.columnId}, sprintId: ${_this.sprintId}, fields: ${_this.fields}, dependsOn: ${_this.dependsOn}, accepted: ${_this.accepted})';
}


}

/// @nodoc
abstract mixin class $ProposedChangeCopyWith<$Res>  {
  factory $ProposedChangeCopyWith(ProposedChange value, $Res Function(ProposedChange) _then) = _$ProposedChangeCopyWithImpl;
@useResult
$Res call({
 int id, ProposalAction action, int? taskId, String? taskKey, String title, TaskType? type, int? columnId, int? sprintId, List<FieldChange> fields, int? dependsOn, bool? accepted
});




}
/// @nodoc
class _$ProposedChangeCopyWithImpl<$Res>
    implements $ProposedChangeCopyWith<$Res> {
  _$ProposedChangeCopyWithImpl(this._self, this._then);

  final ProposedChange _self;
  final $Res Function(ProposedChange) _then;

/// Create a copy of ProposedChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? action = null,Object? taskId = freezed,Object? taskKey = freezed,Object? title = null,Object? type = freezed,Object? columnId = freezed,Object? sprintId = freezed,Object? fields = null,Object? dependsOn = freezed,Object? accepted = freezed,}) {
  return _then(ProposedChange(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ProposalAction,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as int?,taskKey: freezed == taskKey ? _self.taskKey : taskKey // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TaskType?,columnId: freezed == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int?,sprintId: freezed == sprintId ? _self.sprintId : sprintId // ignore: cast_nullable_to_non_nullable
as int?,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<FieldChange>,dependsOn: freezed == dependsOn ? _self.dependsOn : dependsOn // ignore: cast_nullable_to_non_nullable
as int?,accepted: freezed == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProposedChange].
extension ProposedChangePatterns on ProposedChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposedChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposedChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposedChange value)  $default,){
final _that = this;
switch (_that) {
case _ProposedChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposedChange value)?  $default,){
final _that = this;
switch (_that) {
case _ProposedChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  ProposalAction action,  int? taskId,  String? taskKey,  String title,  TaskType? type,  int? columnId,  int? sprintId,  List<FieldChange> fields,  int? dependsOn,  bool? accepted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposedChange() when $default != null:
return $default(_that.id,_that.action,_that.taskId,_that.taskKey,_that.title,_that.type,_that.columnId,_that.sprintId,_that.fields,_that.dependsOn,_that.accepted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  ProposalAction action,  int? taskId,  String? taskKey,  String title,  TaskType? type,  int? columnId,  int? sprintId,  List<FieldChange> fields,  int? dependsOn,  bool? accepted)  $default,) {final _that = this;
switch (_that) {
case _ProposedChange():
return $default(_that.id,_that.action,_that.taskId,_that.taskKey,_that.title,_that.type,_that.columnId,_that.sprintId,_that.fields,_that.dependsOn,_that.accepted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  ProposalAction action,  int? taskId,  String? taskKey,  String title,  TaskType? type,  int? columnId,  int? sprintId,  List<FieldChange> fields,  int? dependsOn,  bool? accepted)?  $default,) {final _that = this;
switch (_that) {
case _ProposedChange() when $default != null:
return $default(_that.id,_that.action,_that.taskId,_that.taskKey,_that.title,_that.type,_that.columnId,_that.sprintId,_that.fields,_that.dependsOn,_that.accepted);case _:
  return null;

}
}

}

/// @nodoc


class _ProposedChange implements ProposedChange {
  const _ProposedChange({required this.id, required this.action, this.taskId, this.taskKey, required this.title, this.type, this.columnId, this.sprintId,  List<FieldChange> fields = const <FieldChange>[], this.dependsOn, this.accepted}): _fields = fields;
  

@override final  int id;
@override final  ProposalAction action;
/// Task it changes; null for a new task or one that was deleted.
@override final  int? taskId;
/// Key of that task, such as "APP-3".
@override final  String? taskKey;
/// Title of the new or changed task.
@override final  String title;
@override final  TaskType? type;
/// Column the task would be in, when it is new or moves.
@override final  int? columnId;
/// Sprint the task would be in.
@override final  int? sprintId;
 final  List<FieldChange> _fields;
@override@JsonKey() List<FieldChange> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}

/// Another change this one needs, such as the task a subtask belongs to.
@override final  int? dependsOn;
/// Whether it was part of what the user accepted; null while pending.
@override final  bool? accepted;

/// Create a copy of ProposedChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposedChangeCopyWith<_ProposedChange> get copyWith => __$ProposedChangeCopyWithImpl<_ProposedChange>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposedChange&&(identical(other.id, id) || other.id == id)&&(identical(other.action, action) || other.action == action)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.taskKey, taskKey) || other.taskKey == taskKey)&&(identical(other.title, title) || other.title == title)&&(identical(other.type, type) || other.type == type)&&(identical(other.columnId, columnId) || other.columnId == columnId)&&(identical(other.sprintId, sprintId) || other.sprintId == sprintId)&&const DeepCollectionEquality().equals(other.fields, _fields)&&(identical(other.dependsOn, dependsOn) || other.dependsOn == dependsOn)&&(identical(other.accepted, accepted) || other.accepted == accepted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,action,taskId,taskKey,title,type,columnId,sprintId,const DeepCollectionEquality().hash(_fields),dependsOn,accepted);
}

@override
String toString() {
    return 'ProposedChange(id: $id, action: $action, taskId: $taskId, taskKey: $taskKey, title: $title, type: $type, columnId: $columnId, sprintId: $sprintId, fields: $fields, dependsOn: $dependsOn, accepted: $accepted)';
}


}

/// @nodoc
abstract mixin class _$ProposedChangeCopyWith<$Res> implements $ProposedChangeCopyWith<$Res> {
  factory _$ProposedChangeCopyWith(_ProposedChange value, $Res Function(_ProposedChange) _then) = __$ProposedChangeCopyWithImpl;
@override @useResult
$Res call({
 int id, ProposalAction action, int? taskId, String? taskKey, String title, TaskType? type, int? columnId, int? sprintId, List<FieldChange> fields, int? dependsOn, bool? accepted
});




}
/// @nodoc
class __$ProposedChangeCopyWithImpl<$Res>
    implements _$ProposedChangeCopyWith<$Res> {
  __$ProposedChangeCopyWithImpl(this._self, this._then);

  final _ProposedChange _self;
  final $Res Function(_ProposedChange) _then;

/// Create a copy of ProposedChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? action = null,Object? taskId = freezed,Object? taskKey = freezed,Object? title = null,Object? type = freezed,Object? columnId = freezed,Object? sprintId = freezed,Object? fields = null,Object? dependsOn = freezed,Object? accepted = freezed,}) {
  return _then(_ProposedChange(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ProposalAction,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as int?,taskKey: freezed == taskKey ? _self.taskKey : taskKey // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TaskType?,columnId: freezed == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int?,sprintId: freezed == sprintId ? _self.sprintId : sprintId // ignore: cast_nullable_to_non_nullable
as int?,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<FieldChange>,dependsOn: freezed == dependsOn ? _self.dependsOn : dependsOn // ignore: cast_nullable_to_non_nullable
as int?,accepted: freezed == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

/// @nodoc
mixin _$FieldChange {

 String get label;/// Current value; null when there is nothing to replace.
 String? get from; String get to;/// The value was changed after the agent looked at it.
 bool get outdated;
/// Create a copy of FieldChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldChangeCopyWith<FieldChange> get copyWith => _$FieldChangeCopyWithImpl<FieldChange>(this as FieldChange, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FieldChange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldChange&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.outdated, _this.outdated) || other.outdated == _this.outdated));
}


@override
int get hashCode {
  final _this = this as FieldChange;
  return Object.hash(runtimeType,_this.label,_this.from,_this.to,_this.outdated);
}

@override
String toString() {
  final _this = this as FieldChange;
  return 'FieldChange(label: ${_this.label}, from: ${_this.from}, to: ${_this.to}, outdated: ${_this.outdated})';
}


}

/// @nodoc
abstract mixin class $FieldChangeCopyWith<$Res>  {
  factory $FieldChangeCopyWith(FieldChange value, $Res Function(FieldChange) _then) = _$FieldChangeCopyWithImpl;
@useResult
$Res call({
 String label, String? from, String to, bool outdated
});




}
/// @nodoc
class _$FieldChangeCopyWithImpl<$Res>
    implements $FieldChangeCopyWith<$Res> {
  _$FieldChangeCopyWithImpl(this._self, this._then);

  final FieldChange _self;
  final $Res Function(FieldChange) _then;

/// Create a copy of FieldChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? from = freezed,Object? to = null,Object? outdated = null,}) {
  return _then(FieldChange(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String?,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,outdated: null == outdated ? _self.outdated : outdated // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FieldChange].
extension FieldChangePatterns on FieldChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FieldChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FieldChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FieldChange value)  $default,){
final _that = this;
switch (_that) {
case _FieldChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FieldChange value)?  $default,){
final _that = this;
switch (_that) {
case _FieldChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  String? from,  String to,  bool outdated)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FieldChange() when $default != null:
return $default(_that.label,_that.from,_that.to,_that.outdated);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  String? from,  String to,  bool outdated)  $default,) {final _that = this;
switch (_that) {
case _FieldChange():
return $default(_that.label,_that.from,_that.to,_that.outdated);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  String? from,  String to,  bool outdated)?  $default,) {final _that = this;
switch (_that) {
case _FieldChange() when $default != null:
return $default(_that.label,_that.from,_that.to,_that.outdated);case _:
  return null;

}
}

}

/// @nodoc


class _FieldChange implements FieldChange {
  const _FieldChange({required this.label, this.from, required this.to, this.outdated = false});
  

@override final  String label;
/// Current value; null when there is nothing to replace.
@override final  String? from;
@override final  String to;
/// The value was changed after the agent looked at it.
@override@JsonKey() final  bool outdated;

/// Create a copy of FieldChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldChangeCopyWith<_FieldChange> get copyWith => __$FieldChangeCopyWithImpl<_FieldChange>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldChange&&(identical(other.label, label) || other.label == label)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.outdated, outdated) || other.outdated == outdated));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,from,to,outdated);
}

@override
String toString() {
    return 'FieldChange(label: $label, from: $from, to: $to, outdated: $outdated)';
}


}

/// @nodoc
abstract mixin class _$FieldChangeCopyWith<$Res> implements $FieldChangeCopyWith<$Res> {
  factory _$FieldChangeCopyWith(_FieldChange value, $Res Function(_FieldChange) _then) = __$FieldChangeCopyWithImpl;
@override @useResult
$Res call({
 String label, String? from, String to, bool outdated
});




}
/// @nodoc
class __$FieldChangeCopyWithImpl<$Res>
    implements _$FieldChangeCopyWith<$Res> {
  __$FieldChangeCopyWithImpl(this._self, this._then);

  final _FieldChange _self;
  final $Res Function(_FieldChange) _then;

/// Create a copy of FieldChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? from = freezed,Object? to = null,Object? outdated = null,}) {
  return _then(_FieldChange(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String?,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,outdated: null == outdated ? _self.outdated : outdated // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ChangeInput {

 ProposalAction get action; int? get taskId;/// Name for a new task, so other changes in the proposal can point to it.
 String? get ref; Map<String, dynamic> get data;
/// Create a copy of ChangeInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangeInputCopyWith<ChangeInput> get copyWith => _$ChangeInputCopyWithImpl<ChangeInput>(this as ChangeInput, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChangeInput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangeInput&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.ref, _this.ref) || other.ref == _this.ref)&&const DeepCollectionEquality().equals(other.data, _this.data));
}


@override
int get hashCode {
  final _this = this as ChangeInput;
  return Object.hash(runtimeType,_this.action,_this.taskId,_this.ref,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as ChangeInput;
  return 'ChangeInput(action: ${_this.action}, taskId: ${_this.taskId}, ref: ${_this.ref}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ChangeInputCopyWith<$Res>  {
  factory $ChangeInputCopyWith(ChangeInput value, $Res Function(ChangeInput) _then) = _$ChangeInputCopyWithImpl;
@useResult
$Res call({
 ProposalAction action, int? taskId, String? ref, Map<String, dynamic> data
});




}
/// @nodoc
class _$ChangeInputCopyWithImpl<$Res>
    implements $ChangeInputCopyWith<$Res> {
  _$ChangeInputCopyWithImpl(this._self, this._then);

  final ChangeInput _self;
  final $Res Function(ChangeInput) _then;

/// Create a copy of ChangeInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? action = null,Object? taskId = freezed,Object? ref = freezed,Object? data = null,}) {
  return _then(ChangeInput(
action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ProposalAction,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as int?,ref: freezed == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as String?,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChangeInput].
extension ChangeInputPatterns on ChangeInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChangeInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChangeInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChangeInput value)  $default,){
final _that = this;
switch (_that) {
case _ChangeInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChangeInput value)?  $default,){
final _that = this;
switch (_that) {
case _ChangeInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ProposalAction action,  int? taskId,  String? ref,  Map<String, dynamic> data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChangeInput() when $default != null:
return $default(_that.action,_that.taskId,_that.ref,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ProposalAction action,  int? taskId,  String? ref,  Map<String, dynamic> data)  $default,) {final _that = this;
switch (_that) {
case _ChangeInput():
return $default(_that.action,_that.taskId,_that.ref,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ProposalAction action,  int? taskId,  String? ref,  Map<String, dynamic> data)?  $default,) {final _that = this;
switch (_that) {
case _ChangeInput() when $default != null:
return $default(_that.action,_that.taskId,_that.ref,_that.data);case _:
  return null;

}
}

}

/// @nodoc


class _ChangeInput implements ChangeInput {
  const _ChangeInput({required this.action, this.taskId, this.ref, required  Map<String, dynamic> data}): _data = data;
  

@override final  ProposalAction action;
@override final  int? taskId;
/// Name for a new task, so other changes in the proposal can point to it.
@override final  String? ref;
 final  Map<String, dynamic> _data;
@override Map<String, dynamic> get data {
  if (_data is EqualUnmodifiableMapView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_data);
}


/// Create a copy of ChangeInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangeInputCopyWith<_ChangeInput> get copyWith => __$ChangeInputCopyWithImpl<_ChangeInput>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangeInput&&(identical(other.action, action) || other.action == action)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.ref, ref) || other.ref == ref)&&const DeepCollectionEquality().equals(other.data, _data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,action,taskId,ref,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'ChangeInput(action: $action, taskId: $taskId, ref: $ref, data: $data)';
}


}

/// @nodoc
abstract mixin class _$ChangeInputCopyWith<$Res> implements $ChangeInputCopyWith<$Res> {
  factory _$ChangeInputCopyWith(_ChangeInput value, $Res Function(_ChangeInput) _then) = __$ChangeInputCopyWithImpl;
@override @useResult
$Res call({
 ProposalAction action, int? taskId, String? ref, Map<String, dynamic> data
});




}
/// @nodoc
class __$ChangeInputCopyWithImpl<$Res>
    implements _$ChangeInputCopyWith<$Res> {
  __$ChangeInputCopyWithImpl(this._self, this._then);

  final _ChangeInput _self;
  final $Res Function(_ChangeInput) _then;

/// Create a copy of ChangeInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? action = null,Object? taskId = freezed,Object? ref = freezed,Object? data = null,}) {
  return _then(_ChangeInput(
action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ProposalAction,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as int?,ref: freezed == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as String?,data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

// dart format on
