// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_draft.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskDraft _$TaskDraftFromJson(Map<String, dynamic> json) => _TaskDraft(
  type: $enumDecode(_$TaskTypeEnumMap, json['type']),
  title: json['title'] as String,
  description: json['description'] as String?,
  descriptionText: json['descriptionText'] as String? ?? '',
  priority:
      $enumDecodeNullable(_$TaskPriorityEnumMap, json['priority']) ??
      TaskPriority.medium,
  columnId: (json['columnId'] as num?)?.toInt(),
  assigneeId: (json['assigneeId'] as num?)?.toInt(),
  reporterId: (json['reporterId'] as num?)?.toInt(),
  parentId: (json['parentId'] as num?)?.toInt(),
  sprintId: (json['sprintId'] as num?)?.toInt(),
  storyPoints: (json['storyPoints'] as num?)?.toInt(),
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  reminderAt: json['reminderAt'] == null
      ? null
      : DateTime.parse(json['reminderAt'] as String),
  labelIds:
      (json['labelIds'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
);

Map<String, dynamic> _$TaskDraftToJson(_TaskDraft instance) =>
    <String, dynamic>{
      'type': _$TaskTypeEnumMap[instance.type]!,
      'title': instance.title,
      'description': instance.description,
      'descriptionText': instance.descriptionText,
      'priority': _$TaskPriorityEnumMap[instance.priority]!,
      'columnId': instance.columnId,
      'assigneeId': instance.assigneeId,
      'reporterId': instance.reporterId,
      'parentId': instance.parentId,
      'sprintId': instance.sprintId,
      'storyPoints': instance.storyPoints,
      'dueDate': instance.dueDate?.toIso8601String(),
      'reminderAt': instance.reminderAt?.toIso8601String(),
      'labelIds': instance.labelIds,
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
