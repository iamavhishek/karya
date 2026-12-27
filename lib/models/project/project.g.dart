// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Project _$ProjectFromJson(Map<String, dynamic> json) => _Project(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  key: json['key'] as String,
  description: json['description'] as String? ?? '',
  color: (json['color'] as num?)?.toInt() ?? 0,
  archived: json['archived'] as bool? ?? false,
  nextTaskNumber: (json['nextTaskNumber'] as num?)?.toInt() ?? 1,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ProjectToJson(_Project instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'key': instance.key,
  'description': instance.description,
  'color': instance.color,
  'archived': instance.archived,
  'nextTaskNumber': instance.nextTaskNumber,
  'createdAt': instance.createdAt.toIso8601String(),
};
