import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task.dart';

part 'task_draft.freezed.dart';
part 'task_draft.g.dart';

/// Editable fields of a task, used for both create and update.
///
/// Nullable fields are cleared on update when null. On create (and update)
/// a null [columnId] means the first todo column (create) or the current
/// column (update). [labelIds] replaces the task's labels.
@freezed
abstract class TaskDraft with _$TaskDraft {
  const factory TaskDraft({
    required TaskType type,
    required String title,
    String? description,
    @Default('') String descriptionText,
    @Default(TaskPriority.medium) TaskPriority priority,
    int? columnId,
    int? assigneeId,

    /// Null on create means the person using the app.
    int? reporterId,
    int? parentId,
    int? sprintId,
    int? storyPoints,
    DateTime? dueDate,
    DateTime? reminderAt,
    @Default(<int>[]) List<int> labelIds,
  }) = _TaskDraft;

  factory TaskDraft.fromJson(Map<String, dynamic> json) =>
      _$TaskDraftFromJson(json);
}

/// Editable copy of an existing task.
extension TaskToDraft on Task {
  TaskDraft toDraft() => TaskDraft(
    type: type,
    title: title,
    description: description,
    descriptionText: descriptionText,
    priority: priority,
    columnId: columnId,
    assigneeId: assigneeId,
    reporterId: reporterId,
    parentId: parentId,
    sprintId: sprintId,
    storyPoints: storyPoints,
    dueDate: dueDate,
    reminderAt: reminderAt,
    labelIds: labels.map((l) => l.id).toList(),
  );
}
