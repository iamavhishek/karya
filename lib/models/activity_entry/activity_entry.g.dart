// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActivityEntry _$ActivityEntryFromJson(Map<String, dynamic> json) =>
    _ActivityEntry(
      id: (json['id'] as num).toInt(),
      taskId: (json['taskId'] as num).toInt(),
      field: $enumDecode(_$ActivityFieldEnumMap, json['field']),
      oldValue: json['oldValue'] as String?,
      newValue: json['newValue'] as String?,
      actor: json['actor'] as String?,
      member: json['member'] == null
          ? null
          : Member.fromJson(json['member'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$ActivityEntryToJson(_ActivityEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'taskId': instance.taskId,
      'field': _$ActivityFieldEnumMap[instance.field]!,
      'oldValue': instance.oldValue,
      'newValue': instance.newValue,
      'actor': instance.actor,
      'member': instance.member?.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$ActivityFieldEnumMap = {
  ActivityField.created: 'created',
  ActivityField.title: 'title',
  ActivityField.description: 'description',
  ActivityField.type: 'type',
  ActivityField.status: 'status',
  ActivityField.priority: 'priority',
  ActivityField.assignee: 'assignee',
  ActivityField.reporter: 'reporter',
  ActivityField.labels: 'labels',
  ActivityField.parent: 'parent',
  ActivityField.sprint: 'sprint',
  ActivityField.storyPoints: 'storyPoints',
  ActivityField.dueDate: 'dueDate',
  ActivityField.reminder: 'reminder',
  ActivityField.checklist: 'checklist',
};
