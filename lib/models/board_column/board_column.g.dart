// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'board_column.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BoardColumn _$BoardColumnFromJson(Map<String, dynamic> json) => _BoardColumn(
  id: (json['id'] as num).toInt(),
  projectId: (json['projectId'] as num).toInt(),
  name: json['name'] as String,
  category: $enumDecode(_$ColumnCategoryEnumMap, json['category']),
  sortOrder: (json['sortOrder'] as num).toInt(),
);

Map<String, dynamic> _$BoardColumnToJson(_BoardColumn instance) =>
    <String, dynamic>{
      'id': instance.id,
      'projectId': instance.projectId,
      'name': instance.name,
      'category': _$ColumnCategoryEnumMap[instance.category]!,
      'sortOrder': instance.sortOrder,
    };

const _$ColumnCategoryEnumMap = {
  ColumnCategory.todo: 'todo',
  ColumnCategory.inProgress: 'inProgress',
  ColumnCategory.done: 'done',
};
