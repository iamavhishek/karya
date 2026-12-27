// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklist_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChecklistItem _$ChecklistItemFromJson(Map<String, dynamic> json) =>
    _ChecklistItem(
      id: (json['id'] as num).toInt(),
      taskId: (json['taskId'] as num).toInt(),
      title: json['title'] as String,
      done: json['done'] as bool? ?? false,
      evidence: json['evidence'] as String? ?? '',
      evidenceBy: json['evidenceBy'] as String?,
    );

Map<String, dynamic> _$ChecklistItemToJson(_ChecklistItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'taskId': instance.taskId,
      'title': instance.title,
      'done': instance.done,
      'evidence': instance.evidence,
      'evidenceBy': instance.evidenceBy,
    };
