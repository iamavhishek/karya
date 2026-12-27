// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sprint.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Sprint _$SprintFromJson(Map<String, dynamic> json) => _Sprint(
  id: (json['id'] as num).toInt(),
  projectId: (json['projectId'] as num).toInt(),
  name: json['name'] as String,
  goal: json['goal'] as String? ?? '',
  state:
      $enumDecodeNullable(_$SprintStateEnumMap, json['state']) ??
      SprintState.planned,
  startDate: json['startDate'] == null
      ? null
      : DateTime.parse(json['startDate'] as String),
  endDate: json['endDate'] == null
      ? null
      : DateTime.parse(json['endDate'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$SprintToJson(_Sprint instance) => <String, dynamic>{
  'id': instance.id,
  'projectId': instance.projectId,
  'name': instance.name,
  'goal': instance.goal,
  'state': _$SprintStateEnumMap[instance.state]!,
  'startDate': instance.startDate?.toIso8601String(),
  'endDate': instance.endDate?.toIso8601String(),
  'completedAt': instance.completedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$SprintStateEnumMap = {
  SprintState.planned: 'planned',
  SprintState.active: 'active',
  SprintState.completed: 'completed',
};
