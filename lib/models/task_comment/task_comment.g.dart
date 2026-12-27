// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_comment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskComment _$TaskCommentFromJson(Map<String, dynamic> json) => _TaskComment(
  id: (json['id'] as num).toInt(),
  taskId: (json['taskId'] as num).toInt(),
  body: json['body'] as String,
  bodyText: json['bodyText'] as String,
  author: json['author'] == null
      ? null
      : Member.fromJson(json['author'] as Map<String, dynamic>),
  agent: json['agent'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$TaskCommentToJson(_TaskComment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'taskId': instance.taskId,
      'body': instance.body,
      'bodyText': instance.bodyText,
      'author': instance.author?.toJson(),
      'agent': instance.agent,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
