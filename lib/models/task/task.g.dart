// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Task _$TaskFromJson(Map<String, dynamic> json) => _Task(
  id: (json['id'] as num).toInt(),
  projectId: (json['projectId'] as num).toInt(),
  number: (json['number'] as num).toInt(),
  key: json['key'] as String,
  type: $enumDecode(_$TaskTypeEnumMap, json['type']),
  title: json['title'] as String,
  description: json['description'] as String?,
  descriptionText: json['descriptionText'] as String? ?? '',
  columnId: (json['columnId'] as num).toInt(),
  column: BoardColumn.fromJson(json['column'] as Map<String, dynamic>),
  priority:
      $enumDecodeNullable(_$TaskPriorityEnumMap, json['priority']) ??
      TaskPriority.medium,
  assigneeId: (json['assigneeId'] as num?)?.toInt(),
  assignee: json['assignee'] == null
      ? null
      : Member.fromJson(json['assignee'] as Map<String, dynamic>),
  reporterId: (json['reporterId'] as num?)?.toInt(),
  reporter: json['reporter'] == null
      ? null
      : Member.fromJson(json['reporter'] as Map<String, dynamic>),
  parentId: (json['parentId'] as num?)?.toInt(),
  parentKey: json['parentKey'] as String?,
  parentTitle: json['parentTitle'] as String?,
  subtaskCount: (json['subtaskCount'] as num?)?.toInt() ?? 0,
  subtaskDoneCount: (json['subtaskDoneCount'] as num?)?.toInt() ?? 0,
  checklistCount: (json['checklistCount'] as num?)?.toInt() ?? 0,
  checklistDoneCount: (json['checklistDoneCount'] as num?)?.toInt() ?? 0,
  sprintId: (json['sprintId'] as num?)?.toInt(),
  labels:
      (json['labels'] as List<dynamic>?)
          ?.map((e) => Label.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Label>[],
  storyPoints: (json['storyPoints'] as num?)?.toInt(),
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  reminderAt: json['reminderAt'] == null
      ? null
      : DateTime.parse(json['reminderAt'] as String),
  rank: (json['rank'] as num).toDouble(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  resolvedAt: json['resolvedAt'] == null
      ? null
      : DateTime.parse(json['resolvedAt'] as String),
);

Map<String, dynamic> _$TaskToJson(_Task instance) => <String, dynamic>{
  'id': instance.id,
  'projectId': instance.projectId,
  'number': instance.number,
  'key': instance.key,
  'type': _$TaskTypeEnumMap[instance.type]!,
  'title': instance.title,
  'description': instance.description,
  'descriptionText': instance.descriptionText,
  'columnId': instance.columnId,
  'column': instance.column.toJson(),
  'priority': _$TaskPriorityEnumMap[instance.priority]!,
  'assigneeId': instance.assigneeId,
  'assignee': instance.assignee?.toJson(),
  'reporterId': instance.reporterId,
  'reporter': instance.reporter?.toJson(),
  'parentId': instance.parentId,
  'parentKey': instance.parentKey,
  'parentTitle': instance.parentTitle,
  'subtaskCount': instance.subtaskCount,
  'subtaskDoneCount': instance.subtaskDoneCount,
  'checklistCount': instance.checklistCount,
  'checklistDoneCount': instance.checklistDoneCount,
  'sprintId': instance.sprintId,
  'labels': instance.labels.map((e) => e.toJson()).toList(),
  'storyPoints': instance.storyPoints,
  'dueDate': instance.dueDate?.toIso8601String(),
  'reminderAt': instance.reminderAt?.toIso8601String(),
  'rank': instance.rank,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'resolvedAt': instance.resolvedAt?.toIso8601String(),
};

const _$TaskTypeEnumMap = {
  TaskType.epic: 'epic',
  TaskType.story: 'story',
  TaskType.task: 'task',
  TaskType.bug: 'bug',
  TaskType.subtask: 'subtask',
};

const _$TaskPriorityEnumMap = {
  TaskPriority.lowest: 'lowest',
  TaskPriority.low: 'low',
  TaskPriority.medium: 'medium',
  TaskPriority.high: 'high',
  TaskPriority.highest: 'highest',
};
