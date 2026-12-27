// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskDraft {

 TaskType get type; String get title; String? get description; String get descriptionText; TaskPriority get priority; int? get columnId; int? get assigneeId;/// Null on create means the person using the app.
 int? get reporterId; int? get parentId; int? get sprintId; int? get storyPoints; DateTime? get dueDate; DateTime? get reminderAt; List<int> get labelIds;
/// Create a copy of TaskDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskDraftCopyWith<TaskDraft> get copyWith => _$TaskDraftCopyWithImpl<TaskDraft>(this as TaskDraft, _$identity);

  /// Serializes this TaskDraft to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskDraft&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.descriptionText, _this.descriptionText) || other.descriptionText == _this.descriptionText)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.columnId, _this.columnId) || other.columnId == _this.columnId)&&(identical(other.assigneeId, _this.assigneeId) || other.assigneeId == _this.assigneeId)&&(identical(other.reporterId, _this.reporterId) || other.reporterId == _this.reporterId)&&(identical(other.parentId, _this.parentId) || other.parentId == _this.parentId)&&(identical(other.sprintId, _this.sprintId) || other.sprintId == _this.sprintId)&&(identical(other.storyPoints, _this.storyPoints) || other.storyPoints == _this.storyPoints)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.reminderAt, _this.reminderAt) || other.reminderAt == _this.reminderAt)&&const DeepCollectionEquality().equals(other.labelIds, _this.labelIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskDraft;
  return Object.hash(runtimeType,_this.type,_this.title,_this.description,_this.descriptionText,_this.priority,_this.columnId,_this.assigneeId,_this.reporterId,_this.parentId,_this.sprintId,_this.storyPoints,_this.dueDate,_this.reminderAt,const DeepCollectionEquality().hash(_this.labelIds));
}

@override
String toString() {
  final _this = this as TaskDraft;
  return 'TaskDraft(type: ${_this.type}, title: ${_this.title}, description: ${_this.description}, descriptionText: ${_this.descriptionText}, priority: ${_this.priority}, columnId: ${_this.columnId}, assigneeId: ${_this.assigneeId}, reporterId: ${_this.reporterId}, parentId: ${_this.parentId}, sprintId: ${_this.sprintId}, storyPoints: ${_this.storyPoints}, dueDate: ${_this.dueDate}, reminderAt: ${_this.reminderAt}, labelIds: ${_this.labelIds})';
}


}

/// @nodoc
abstract mixin class $TaskDraftCopyWith<$Res>  {
  factory $TaskDraftCopyWith(TaskDraft value, $Res Function(TaskDraft) _then) = _$TaskDraftCopyWithImpl;
@useResult
$Res call({
 TaskType type, String title, String? description, String descriptionText, TaskPriority priority, int? columnId, int? assigneeId, int? reporterId, int? parentId, int? sprintId, int? storyPoints, DateTime? dueDate, DateTime? reminderAt, List<int> labelIds
});




}
/// @nodoc
class _$TaskDraftCopyWithImpl<$Res>
    implements $TaskDraftCopyWith<$Res> {
  _$TaskDraftCopyWithImpl(this._self, this._then);

  final TaskDraft _self;
  final $Res Function(TaskDraft) _then;

/// Create a copy of TaskDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? title = null,Object? description = freezed,Object? descriptionText = null,Object? priority = null,Object? columnId = freezed,Object? assigneeId = freezed,Object? reporterId = freezed,Object? parentId = freezed,Object? sprintId = freezed,Object? storyPoints = freezed,Object? dueDate = freezed,Object? reminderAt = freezed,Object? labelIds = null,}) {
  return _then(TaskDraft(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TaskType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,descriptionText: null == descriptionText ? _self.descriptionText : descriptionText // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority,columnId: freezed == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as int?,reporterId: freezed == reporterId ? _self.reporterId : reporterId // ignore: cast_nullable_to_non_nullable
as int?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,sprintId: freezed == sprintId ? _self.sprintId : sprintId // ignore: cast_nullable_to_non_nullable
as int?,storyPoints: freezed == storyPoints ? _self.storyPoints : storyPoints // ignore: cast_nullable_to_non_nullable
as int?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,labelIds: null == labelIds ? _self.labelIds : labelIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskDraft].
extension TaskDraftPatterns on TaskDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskDraft value)  $default,){
final _that = this;
switch (_that) {
case _TaskDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskDraft value)?  $default,){
final _that = this;
switch (_that) {
case _TaskDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TaskType type,  String title,  String? description,  String descriptionText,  TaskPriority priority,  int? columnId,  int? assigneeId,  int? reporterId,  int? parentId,  int? sprintId,  int? storyPoints,  DateTime? dueDate,  DateTime? reminderAt,  List<int> labelIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskDraft() when $default != null:
return $default(_that.type,_that.title,_that.description,_that.descriptionText,_that.priority,_that.columnId,_that.assigneeId,_that.reporterId,_that.parentId,_that.sprintId,_that.storyPoints,_that.dueDate,_that.reminderAt,_that.labelIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TaskType type,  String title,  String? description,  String descriptionText,  TaskPriority priority,  int? columnId,  int? assigneeId,  int? reporterId,  int? parentId,  int? sprintId,  int? storyPoints,  DateTime? dueDate,  DateTime? reminderAt,  List<int> labelIds)  $default,) {final _that = this;
switch (_that) {
case _TaskDraft():
return $default(_that.type,_that.title,_that.description,_that.descriptionText,_that.priority,_that.columnId,_that.assigneeId,_that.reporterId,_that.parentId,_that.sprintId,_that.storyPoints,_that.dueDate,_that.reminderAt,_that.labelIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TaskType type,  String title,  String? description,  String descriptionText,  TaskPriority priority,  int? columnId,  int? assigneeId,  int? reporterId,  int? parentId,  int? sprintId,  int? storyPoints,  DateTime? dueDate,  DateTime? reminderAt,  List<int> labelIds)?  $default,) {final _that = this;
switch (_that) {
case _TaskDraft() when $default != null:
return $default(_that.type,_that.title,_that.description,_that.descriptionText,_that.priority,_that.columnId,_that.assigneeId,_that.reporterId,_that.parentId,_that.sprintId,_that.storyPoints,_that.dueDate,_that.reminderAt,_that.labelIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskDraft implements TaskDraft {
  const _TaskDraft({required this.type, required this.title, this.description, this.descriptionText = '', this.priority = TaskPriority.medium, this.columnId, this.assigneeId, this.reporterId, this.parentId, this.sprintId, this.storyPoints, this.dueDate, this.reminderAt,  List<int> labelIds = const <int>[]}): _labelIds = labelIds;
  factory _TaskDraft.fromJson(Map<String, dynamic> json) => _$TaskDraftFromJson(json);

@override final  TaskType type;
@override final  String title;
@override final  String? description;
@override@JsonKey() final  String descriptionText;
@override@JsonKey() final  TaskPriority priority;
@override final  int? columnId;
@override final  int? assigneeId;
/// Null on create means the person using the app.
@override final  int? reporterId;
@override final  int? parentId;
@override final  int? sprintId;
@override final  int? storyPoints;
@override final  DateTime? dueDate;
@override final  DateTime? reminderAt;
 final  List<int> _labelIds;
@override@JsonKey() List<int> get labelIds {
  if (_labelIds is EqualUnmodifiableListView) return _labelIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labelIds);
}


/// Create a copy of TaskDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskDraftCopyWith<_TaskDraft> get copyWith => __$TaskDraftCopyWithImpl<_TaskDraft>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskDraftToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskDraft&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.descriptionText, descriptionText) || other.descriptionText == descriptionText)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.columnId, columnId) || other.columnId == columnId)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.reporterId, reporterId) || other.reporterId == reporterId)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.sprintId, sprintId) || other.sprintId == sprintId)&&(identical(other.storyPoints, storyPoints) || other.storyPoints == storyPoints)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&const DeepCollectionEquality().equals(other.labelIds, _labelIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,title,description,descriptionText,priority,columnId,assigneeId,reporterId,parentId,sprintId,storyPoints,dueDate,reminderAt,const DeepCollectionEquality().hash(_labelIds));
}

@override
String toString() {
    return 'TaskDraft(type: $type, title: $title, description: $description, descriptionText: $descriptionText, priority: $priority, columnId: $columnId, assigneeId: $assigneeId, reporterId: $reporterId, parentId: $parentId, sprintId: $sprintId, storyPoints: $storyPoints, dueDate: $dueDate, reminderAt: $reminderAt, labelIds: $labelIds)';
}


}

/// @nodoc
abstract mixin class _$TaskDraftCopyWith<$Res> implements $TaskDraftCopyWith<$Res> {
  factory _$TaskDraftCopyWith(_TaskDraft value, $Res Function(_TaskDraft) _then) = __$TaskDraftCopyWithImpl;
@override @useResult
$Res call({
 TaskType type, String title, String? description, String descriptionText, TaskPriority priority, int? columnId, int? assigneeId, int? reporterId, int? parentId, int? sprintId, int? storyPoints, DateTime? dueDate, DateTime? reminderAt, List<int> labelIds
});




}
/// @nodoc
class __$TaskDraftCopyWithImpl<$Res>
    implements _$TaskDraftCopyWith<$Res> {
  __$TaskDraftCopyWithImpl(this._self, this._then);

  final _TaskDraft _self;
  final $Res Function(_TaskDraft) _then;

/// Create a copy of TaskDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? title = null,Object? description = freezed,Object? descriptionText = null,Object? priority = null,Object? columnId = freezed,Object? assigneeId = freezed,Object? reporterId = freezed,Object? parentId = freezed,Object? sprintId = freezed,Object? storyPoints = freezed,Object? dueDate = freezed,Object? reminderAt = freezed,Object? labelIds = null,}) {
  return _then(_TaskDraft(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TaskType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,descriptionText: null == descriptionText ? _self.descriptionText : descriptionText // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority,columnId: freezed == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as int?,reporterId: freezed == reporterId ? _self.reporterId : reporterId // ignore: cast_nullable_to_non_nullable
as int?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,sprintId: freezed == sprintId ? _self.sprintId : sprintId // ignore: cast_nullable_to_non_nullable
as int?,storyPoints: freezed == storyPoints ? _self.storyPoints : storyPoints // ignore: cast_nullable_to_non_nullable
as int?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,labelIds: null == labelIds ? _self._labelIds : labelIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on
