import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/task/task.dart';

part 'task_filter.freezed.dart';

/// Filters shared by the board, backlog and list. Empty sets match all.
@freezed
abstract class TaskFilter with _$TaskFilter {
  const factory TaskFilter({
    @Default('') String text,
    @Default(<TaskType>{}) Set<TaskType> types,
    @Default(<TaskPriority>{}) Set<TaskPriority> priorities,

    /// Null in the set means unassigned.
    @Default(<int?>{}) Set<int?> assigneeIds,
    @Default(<int>{}) Set<int> labelIds,
    int? epicId,

    /// Open tasks that lack one of these.
    @Default(<TaskGap>{}) Set<TaskGap> missing,
  }) = _TaskFilter;

  const TaskFilter._();

  bool get isEmpty => this == const TaskFilter();

  /// Whether [t] is open and lacks [gap]. Epics are planned by their tasks,
  /// and subtasks are estimated with their parent.
  static bool lacks(Task t, TaskGap gap) =>
      t.resolvedAt == null &&
      t.type != TaskType.epic &&
      switch (gap) {
        TaskGap.assignee => t.assigneeId == null,
        TaskGap.dueDate => t.dueDate == null,
        TaskGap.estimate => t.storyPoints == null && t.type != TaskType.subtask,
      };

  /// The [tasks] that match; the same list when there is no filter.
  List<Task> apply(List<Task> tasks) {
    if (isEmpty) return tasks;
    final String query = text.trim().toLowerCase();
    return tasks.where((t) => _matches(t, query)).toList();
  }

  bool _matches(Task t, String query) =>
      (types.isEmpty || types.contains(t.type)) &&
      (priorities.isEmpty || priorities.contains(t.priority)) &&
      (assigneeIds.isEmpty || assigneeIds.contains(t.assigneeId)) &&
      (labelIds.isEmpty || t.labels.any((l) => labelIds.contains(l.id))) &&
      (epicId == null || t.parentId == epicId) &&
      (missing.isEmpty || missing.any((g) => lacks(t, g))) &&
      (query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          t.key.toLowerCase().contains(query));
}
