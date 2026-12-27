import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/member/member.dart';

part 'task.freezed.dart';
part 'task.g.dart';

/// A task with its resolved display data: key, column, assignee, labels,
/// parent key/title and subtask counts.
@freezed
abstract class Task with _$Task {
  const factory Task({
    required int id,
    required int projectId,
    required int number,
    required String key,
    required TaskType type,
    required String title,
    String? description,
    @Default('') String descriptionText,
    required int columnId,
    required BoardColumn column,
    @Default(TaskPriority.medium) TaskPriority priority,
    int? assigneeId,
    Member? assignee,
    int? reporterId,
    Member? reporter,
    int? parentId,
    String? parentKey,
    String? parentTitle,
    @Default(0) int subtaskCount,
    @Default(0) int subtaskDoneCount,
    @Default(0) int checklistCount,
    @Default(0) int checklistDoneCount,
    int? sprintId,
    @Default(<Label>[]) List<Label> labels,
    int? storyPoints,
    DateTime? dueDate,
    DateTime? reminderAt,
    required double rank,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? resolvedAt,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}
