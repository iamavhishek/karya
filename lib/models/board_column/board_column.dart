import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/enums/enums.dart';

part 'board_column.freezed.dart';
part 'board_column.g.dart';

/// A column on a project's board.
@freezed
abstract class BoardColumn with _$BoardColumn {
  const factory BoardColumn({
    required int id,
    required int projectId,
    required String name,
    required ColumnCategory category,
    required int sortOrder,
  }) = _BoardColumn;

  factory BoardColumn.fromJson(Map<String, dynamic> json) =>
      _$BoardColumnFromJson(json);
}
