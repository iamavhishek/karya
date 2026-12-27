// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_link.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskLink _$TaskLinkFromJson(Map<String, dynamic> json) => _TaskLink(
  id: (json['id'] as num).toInt(),
  sourceId: (json['sourceId'] as num).toInt(),
  targetId: (json['targetId'] as num).toInt(),
  type: $enumDecode(_$LinkTypeEnumMap, json['type']),
);

Map<String, dynamic> _$TaskLinkToJson(_TaskLink instance) => <String, dynamic>{
  'id': instance.id,
  'sourceId': instance.sourceId,
  'targetId': instance.targetId,
  'type': _$LinkTypeEnumMap[instance.type]!,
};

const _$LinkTypeEnumMap = {
  LinkType.blocks: 'blocks',
  LinkType.relates: 'relates',
  LinkType.duplicates: 'duplicates',
};
