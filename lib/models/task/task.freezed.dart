// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Task {

 int get id; int get projectId; int get number; String get key; TaskType get type; String get title; String? get description; String get descriptionText; int get columnId; BoardColumn get column; TaskPriority get priority; int? get assigneeId; Member? get assignee; int? get reporterId; Member? get reporter; int? get parentId; String? get parentKey; String? get parentTitle; int get subtaskCount; int get subtaskDoneCount; int get checklistCount; int get checklistDoneCount; int? get sprintId; List<Label> get labels; int? get storyPoints; DateTime? get dueDate; DateTime? get reminderAt; double get rank; DateTime get createdAt; DateTime get updatedAt; DateTime? get resolvedAt;
/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskCopyWith<Task> get copyWith => _$TaskCopyWithImpl<Task>(this as Task, _$identity);

  /// Serializes this Task to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Task;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Task&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.descriptionText, _this.descriptionText) || other.descriptionText == _this.descriptionText)&&(identical(other.columnId, _this.columnId) || other.columnId == _this.columnId)&&(identical(other.column, _this.column) || other.column == _this.column)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.assigneeId, _this.assigneeId) || other.assigneeId == _this.assigneeId)&&(identical(other.assignee, _this.assignee) || other.assignee == _this.assignee)&&(identical(other.reporterId, _this.reporterId) || other.reporterId == _this.reporterId)&&(identical(other.reporter, _this.reporter) || other.reporter == _this.reporter)&&(identical(other.parentId, _this.parentId) || other.parentId == _this.parentId)&&(identical(other.parentKey, _this.parentKey) || other.parentKey == _this.parentKey)&&(identical(other.parentTitle, _this.parentTitle) || other.parentTitle == _this.parentTitle)&&(identical(other.subtaskCount, _this.subtaskCount) || other.subtaskCount == _this.subtaskCount)&&(identical(other.subtaskDoneCount, _this.subtaskDoneCount) || other.subtaskDoneCount == _this.subtaskDoneCount)&&(identical(other.checklistCount, _this.checklistCount) || other.checklistCount == _this.checklistCount)&&(identical(other.checklistDoneCount, _this.checklistDoneCount) || other.checklistDoneCount == _this.checklistDoneCount)&&(identical(other.sprintId, _this.sprintId) || other.sprintId == _this.sprintId)&&const DeepCollectionEquality().equals(other.labels, _this.labels)&&(identical(other.storyPoints, _this.storyPoints) || other.storyPoints == _this.storyPoints)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.reminderAt, _this.reminderAt) || other.reminderAt == _this.reminderAt)&&(identical(other.rank, _this.rank) || other.rank == _this.rank)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Task;
  return Object.hashAll([runtimeType,_this.id,_this.projectId,_this.number,_this.key,_this.type,_this.title,_this.description,_this.descriptionText,_this.columnId,_this.column,_this.priority,_this.assigneeId,_this.assignee,_this.reporterId,_this.reporter,_this.parentId,_this.parentKey,_this.parentTitle,_this.subtaskCount,_this.subtaskDoneCount,_this.checklistCount,_this.checklistDoneCount,_this.sprintId,const DeepCollectionEquality().hash(_this.labels),_this.storyPoints,_this.dueDate,_this.reminderAt,_this.rank,_this.createdAt,_this.updatedAt,_this.resolvedAt]);
}

@override
String toString() {
  final _this = this as Task;
  return 'Task(id: ${_this.id}, projectId: ${_this.projectId}, number: ${_this.number}, key: ${_this.key}, type: ${_this.type}, title: ${_this.title}, description: ${_this.description}, descriptionText: ${_this.descriptionText}, columnId: ${_this.columnId}, column: ${_this.column}, priority: ${_this.priority}, assigneeId: ${_this.assigneeId}, assignee: ${_this.assignee}, reporterId: ${_this.reporterId}, reporter: ${_this.reporter}, parentId: ${_this.parentId}, parentKey: ${_this.parentKey}, parentTitle: ${_this.parentTitle}, subtaskCount: ${_this.subtaskCount}, subtaskDoneCount: ${_this.subtaskDoneCount}, checklistCount: ${_this.checklistCount}, checklistDoneCount: ${_this.checklistDoneCount}, sprintId: ${_this.sprintId}, labels: ${_this.labels}, storyPoints: ${_this.storyPoints}, dueDate: ${_this.dueDate}, reminderAt: ${_this.reminderAt}, rank: ${_this.rank}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, resolvedAt: ${_this.resolvedAt})';
}


}

/// @nodoc
abstract mixin class $TaskCopyWith<$Res>  {
  factory $TaskCopyWith(Task value, $Res Function(Task) _then) = _$TaskCopyWithImpl;
@useResult
$Res call({
 int id, int projectId, int number, String key, TaskType type, String title, String? description, String descriptionText, int columnId, BoardColumn column, TaskPriority priority, int? assigneeId, Member? assignee, int? reporterId, Member? reporter, int? parentId, String? parentKey, String? parentTitle, int subtaskCount, int subtaskDoneCount, int checklistCount, int checklistDoneCount, int? sprintId, List<Label> labels, int? storyPoints, DateTime? dueDate, DateTime? reminderAt, double rank, DateTime createdAt, DateTime updatedAt, DateTime? resolvedAt
});


$BoardColumnCopyWith<$Res> get column;$MemberCopyWith<$Res>? get assignee;$MemberCopyWith<$Res>? get reporter;

}
/// @nodoc
class _$TaskCopyWithImpl<$Res>
    implements $TaskCopyWith<$Res> {
  _$TaskCopyWithImpl(this._self, this._then);

  final Task _self;
  final $Res Function(Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? projectId = null,Object? number = null,Object? key = null,Object? type = null,Object? title = null,Object? description = freezed,Object? descriptionText = null,Object? columnId = null,Object? column = null,Object? priority = null,Object? assigneeId = freezed,Object? assignee = freezed,Object? reporterId = freezed,Object? reporter = freezed,Object? parentId = freezed,Object? parentKey = freezed,Object? parentTitle = freezed,Object? subtaskCount = null,Object? subtaskDoneCount = null,Object? checklistCount = null,Object? checklistDoneCount = null,Object? sprintId = freezed,Object? labels = null,Object? storyPoints = freezed,Object? dueDate = freezed,Object? reminderAt = freezed,Object? rank = null,Object? createdAt = null,Object? updatedAt = null,Object? resolvedAt = freezed,}) {
  return _then(Task(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TaskType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,descriptionText: null == descriptionText ? _self.descriptionText : descriptionText // ignore: cast_nullable_to_non_nullable
as String,columnId: null == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int,column: null == column ? _self.column : column // ignore: cast_nullable_to_non_nullable
as BoardColumn,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as int?,assignee: freezed == assignee ? _self.assignee : assignee // ignore: cast_nullable_to_non_nullable
as Member?,reporterId: freezed == reporterId ? _self.reporterId : reporterId // ignore: cast_nullable_to_non_nullable
as int?,reporter: freezed == reporter ? _self.reporter : reporter // ignore: cast_nullable_to_non_nullable
as Member?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,parentKey: freezed == parentKey ? _self.parentKey : parentKey // ignore: cast_nullable_to_non_nullable
as String?,parentTitle: freezed == parentTitle ? _self.parentTitle : parentTitle // ignore: cast_nullable_to_non_nullable
as String?,subtaskCount: null == subtaskCount ? _self.subtaskCount : subtaskCount // ignore: cast_nullable_to_non_nullable
as int,subtaskDoneCount: null == subtaskDoneCount ? _self.subtaskDoneCount : subtaskDoneCount // ignore: cast_nullable_to_non_nullable
as int,checklistCount: null == checklistCount ? _self.checklistCount : checklistCount // ignore: cast_nullable_to_non_nullable
as int,checklistDoneCount: null == checklistDoneCount ? _self.checklistDoneCount : checklistDoneCount // ignore: cast_nullable_to_non_nullable
as int,sprintId: freezed == sprintId ? _self.sprintId : sprintId // ignore: cast_nullable_to_non_nullable
as int?,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as List<Label>,storyPoints: freezed == storyPoints ? _self.storyPoints : storyPoints // ignore: cast_nullable_to_non_nullable
as int?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoardColumnCopyWith<$Res> get column {
  
  return $BoardColumnCopyWith<$Res>(_self.column, (value) {
    return _then(_self.copyWith(column: value));
  });
}/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberCopyWith<$Res>? get assignee {
    if (_self.assignee == null) {
    return null;
  }

  return $MemberCopyWith<$Res>(_self.assignee!, (value) {
    return _then(_self.copyWith(assignee: value));
  });
}/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberCopyWith<$Res>? get reporter {
    if (_self.reporter == null) {
    return null;
  }

  return $MemberCopyWith<$Res>(_self.reporter!, (value) {
    return _then(_self.copyWith(reporter: value));
  });
}
}


/// Adds pattern-matching-related methods to [Task].
extension TaskPatterns on Task {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Task value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Task() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Task value)  $default,){
final _that = this;
switch (_that) {
case _Task():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Task value)?  $default,){
final _that = this;
switch (_that) {
case _Task() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int projectId,  int number,  String key,  TaskType type,  String title,  String? description,  String descriptionText,  int columnId,  BoardColumn column,  TaskPriority priority,  int? assigneeId,  Member? assignee,  int? reporterId,  Member? reporter,  int? parentId,  String? parentKey,  String? parentTitle,  int subtaskCount,  int subtaskDoneCount,  int checklistCount,  int checklistDoneCount,  int? sprintId,  List<Label> labels,  int? storyPoints,  DateTime? dueDate,  DateTime? reminderAt,  double rank,  DateTime createdAt,  DateTime updatedAt,  DateTime? resolvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.projectId,_that.number,_that.key,_that.type,_that.title,_that.description,_that.descriptionText,_that.columnId,_that.column,_that.priority,_that.assigneeId,_that.assignee,_that.reporterId,_that.reporter,_that.parentId,_that.parentKey,_that.parentTitle,_that.subtaskCount,_that.subtaskDoneCount,_that.checklistCount,_that.checklistDoneCount,_that.sprintId,_that.labels,_that.storyPoints,_that.dueDate,_that.reminderAt,_that.rank,_that.createdAt,_that.updatedAt,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int projectId,  int number,  String key,  TaskType type,  String title,  String? description,  String descriptionText,  int columnId,  BoardColumn column,  TaskPriority priority,  int? assigneeId,  Member? assignee,  int? reporterId,  Member? reporter,  int? parentId,  String? parentKey,  String? parentTitle,  int subtaskCount,  int subtaskDoneCount,  int checklistCount,  int checklistDoneCount,  int? sprintId,  List<Label> labels,  int? storyPoints,  DateTime? dueDate,  DateTime? reminderAt,  double rank,  DateTime createdAt,  DateTime updatedAt,  DateTime? resolvedAt)  $default,) {final _that = this;
switch (_that) {
case _Task():
return $default(_that.id,_that.projectId,_that.number,_that.key,_that.type,_that.title,_that.description,_that.descriptionText,_that.columnId,_that.column,_that.priority,_that.assigneeId,_that.assignee,_that.reporterId,_that.reporter,_that.parentId,_that.parentKey,_that.parentTitle,_that.subtaskCount,_that.subtaskDoneCount,_that.checklistCount,_that.checklistDoneCount,_that.sprintId,_that.labels,_that.storyPoints,_that.dueDate,_that.reminderAt,_that.rank,_that.createdAt,_that.updatedAt,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int projectId,  int number,  String key,  TaskType type,  String title,  String? description,  String descriptionText,  int columnId,  BoardColumn column,  TaskPriority priority,  int? assigneeId,  Member? assignee,  int? reporterId,  Member? reporter,  int? parentId,  String? parentKey,  String? parentTitle,  int subtaskCount,  int subtaskDoneCount,  int checklistCount,  int checklistDoneCount,  int? sprintId,  List<Label> labels,  int? storyPoints,  DateTime? dueDate,  DateTime? reminderAt,  double rank,  DateTime createdAt,  DateTime updatedAt,  DateTime? resolvedAt)?  $default,) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.projectId,_that.number,_that.key,_that.type,_that.title,_that.description,_that.descriptionText,_that.columnId,_that.column,_that.priority,_that.assigneeId,_that.assignee,_that.reporterId,_that.reporter,_that.parentId,_that.parentKey,_that.parentTitle,_that.subtaskCount,_that.subtaskDoneCount,_that.checklistCount,_that.checklistDoneCount,_that.sprintId,_that.labels,_that.storyPoints,_that.dueDate,_that.reminderAt,_that.rank,_that.createdAt,_that.updatedAt,_that.resolvedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Task implements Task {
  const _Task({required this.id, required this.projectId, required this.number, required this.key, required this.type, required this.title, this.description, this.descriptionText = '', required this.columnId, required this.column, this.priority = TaskPriority.medium, this.assigneeId, this.assignee, this.reporterId, this.reporter, this.parentId, this.parentKey, this.parentTitle, this.subtaskCount = 0, this.subtaskDoneCount = 0, this.checklistCount = 0, this.checklistDoneCount = 0, this.sprintId,  List<Label> labels = const <Label>[], this.storyPoints, this.dueDate, this.reminderAt, required this.rank, required this.createdAt, required this.updatedAt, this.resolvedAt}): _labels = labels;
  factory _Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);

@override final  int id;
@override final  int projectId;
@override final  int number;
@override final  String key;
@override final  TaskType type;
@override final  String title;
@override final  String? description;
@override@JsonKey() final  String descriptionText;
@override final  int columnId;
@override final  BoardColumn column;
@override@JsonKey() final  TaskPriority priority;
@override final  int? assigneeId;
@override final  Member? assignee;
@override final  int? reporterId;
@override final  Member? reporter;
@override final  int? parentId;
@override final  String? parentKey;
@override final  String? parentTitle;
@override@JsonKey() final  int subtaskCount;
@override@JsonKey() final  int subtaskDoneCount;
@override@JsonKey() final  int checklistCount;
@override@JsonKey() final  int checklistDoneCount;
@override final  int? sprintId;
 final  List<Label> _labels;
@override@JsonKey() List<Label> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}

@override final  int? storyPoints;
@override final  DateTime? dueDate;
@override final  DateTime? reminderAt;
@override final  double rank;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? resolvedAt;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskCopyWith<_Task> get copyWith => __$TaskCopyWithImpl<_Task>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Task&&(identical(other.id, id) || other.id == id)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.number, number) || other.number == number)&&(identical(other.key, key) || other.key == key)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.descriptionText, descriptionText) || other.descriptionText == descriptionText)&&(identical(other.columnId, columnId) || other.columnId == columnId)&&(identical(other.column, column) || other.column == column)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.assignee, assignee) || other.assignee == assignee)&&(identical(other.reporterId, reporterId) || other.reporterId == reporterId)&&(identical(other.reporter, reporter) || other.reporter == reporter)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.parentKey, parentKey) || other.parentKey == parentKey)&&(identical(other.parentTitle, parentTitle) || other.parentTitle == parentTitle)&&(identical(other.subtaskCount, subtaskCount) || other.subtaskCount == subtaskCount)&&(identical(other.subtaskDoneCount, subtaskDoneCount) || other.subtaskDoneCount == subtaskDoneCount)&&(identical(other.checklistCount, checklistCount) || other.checklistCount == checklistCount)&&(identical(other.checklistDoneCount, checklistDoneCount) || other.checklistDoneCount == checklistDoneCount)&&(identical(other.sprintId, sprintId) || other.sprintId == sprintId)&&const DeepCollectionEquality().equals(other.labels, _labels)&&(identical(other.storyPoints, storyPoints) || other.storyPoints == storyPoints)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,projectId,number,key,type,title,description,descriptionText,columnId,column,priority,assigneeId,assignee,reporterId,reporter,parentId,parentKey,parentTitle,subtaskCount,subtaskDoneCount,checklistCount,checklistDoneCount,sprintId,const DeepCollectionEquality().hash(_labels),storyPoints,dueDate,reminderAt,rank,createdAt,updatedAt,resolvedAt]);
}

@override
String toString() {
    return 'Task(id: $id, projectId: $projectId, number: $number, key: $key, type: $type, title: $title, description: $description, descriptionText: $descriptionText, columnId: $columnId, column: $column, priority: $priority, assigneeId: $assigneeId, assignee: $assignee, reporterId: $reporterId, reporter: $reporter, parentId: $parentId, parentKey: $parentKey, parentTitle: $parentTitle, subtaskCount: $subtaskCount, subtaskDoneCount: $subtaskDoneCount, checklistCount: $checklistCount, checklistDoneCount: $checklistDoneCount, sprintId: $sprintId, labels: $labels, storyPoints: $storyPoints, dueDate: $dueDate, reminderAt: $reminderAt, rank: $rank, createdAt: $createdAt, updatedAt: $updatedAt, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class _$TaskCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory _$TaskCopyWith(_Task value, $Res Function(_Task) _then) = __$TaskCopyWithImpl;
@override @useResult
$Res call({
 int id, int projectId, int number, String key, TaskType type, String title, String? description, String descriptionText, int columnId, BoardColumn column, TaskPriority priority, int? assigneeId, Member? assignee, int? reporterId, Member? reporter, int? parentId, String? parentKey, String? parentTitle, int subtaskCount, int subtaskDoneCount, int checklistCount, int checklistDoneCount, int? sprintId, List<Label> labels, int? storyPoints, DateTime? dueDate, DateTime? reminderAt, double rank, DateTime createdAt, DateTime updatedAt, DateTime? resolvedAt
});


@override $BoardColumnCopyWith<$Res> get column;@override $MemberCopyWith<$Res>? get assignee;@override $MemberCopyWith<$Res>? get reporter;

}
/// @nodoc
class __$TaskCopyWithImpl<$Res>
    implements _$TaskCopyWith<$Res> {
  __$TaskCopyWithImpl(this._self, this._then);

  final _Task _self;
  final $Res Function(_Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? projectId = null,Object? number = null,Object? key = null,Object? type = null,Object? title = null,Object? description = freezed,Object? descriptionText = null,Object? columnId = null,Object? column = null,Object? priority = null,Object? assigneeId = freezed,Object? assignee = freezed,Object? reporterId = freezed,Object? reporter = freezed,Object? parentId = freezed,Object? parentKey = freezed,Object? parentTitle = freezed,Object? subtaskCount = null,Object? subtaskDoneCount = null,Object? checklistCount = null,Object? checklistDoneCount = null,Object? sprintId = freezed,Object? labels = null,Object? storyPoints = freezed,Object? dueDate = freezed,Object? reminderAt = freezed,Object? rank = null,Object? createdAt = null,Object? updatedAt = null,Object? resolvedAt = freezed,}) {
  return _then(_Task(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TaskType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,descriptionText: null == descriptionText ? _self.descriptionText : descriptionText // ignore: cast_nullable_to_non_nullable
as String,columnId: null == columnId ? _self.columnId : columnId // ignore: cast_nullable_to_non_nullable
as int,column: null == column ? _self.column : column // ignore: cast_nullable_to_non_nullable
as BoardColumn,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as int?,assignee: freezed == assignee ? _self.assignee : assignee // ignore: cast_nullable_to_non_nullable
as Member?,reporterId: freezed == reporterId ? _self.reporterId : reporterId // ignore: cast_nullable_to_non_nullable
as int?,reporter: freezed == reporter ? _self.reporter : reporter // ignore: cast_nullable_to_non_nullable
as Member?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,parentKey: freezed == parentKey ? _self.parentKey : parentKey // ignore: cast_nullable_to_non_nullable
as String?,parentTitle: freezed == parentTitle ? _self.parentTitle : parentTitle // ignore: cast_nullable_to_non_nullable
as String?,subtaskCount: null == subtaskCount ? _self.subtaskCount : subtaskCount // ignore: cast_nullable_to_non_nullable
as int,subtaskDoneCount: null == subtaskDoneCount ? _self.subtaskDoneCount : subtaskDoneCount // ignore: cast_nullable_to_non_nullable
as int,checklistCount: null == checklistCount ? _self.checklistCount : checklistCount // ignore: cast_nullable_to_non_nullable
as int,checklistDoneCount: null == checklistDoneCount ? _self.checklistDoneCount : checklistDoneCount // ignore: cast_nullable_to_non_nullable
as int,sprintId: freezed == sprintId ? _self.sprintId : sprintId // ignore: cast_nullable_to_non_nullable
as int?,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<Label>,storyPoints: freezed == storyPoints ? _self.storyPoints : storyPoints // ignore: cast_nullable_to_non_nullable
as int?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as double,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoardColumnCopyWith<$Res> get column {
  
  return $BoardColumnCopyWith<$Res>(_self.column, (value) {
    return _then(_self.copyWith(column: value));
  });
}/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberCopyWith<$Res>? get assignee {
    if (_self.assignee == null) {
    return null;
  }

  return $MemberCopyWith<$Res>(_self.assignee!, (value) {
    return _then(_self.copyWith(assignee: value));
  });
}/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberCopyWith<$Res>? get reporter {
    if (_self.reporter == null) {
    return null;
  }

  return $MemberCopyWith<$Res>(_self.reporter!, (value) {
    return _then(_self.copyWith(reporter: value));
  });
}
}

// dart format on
