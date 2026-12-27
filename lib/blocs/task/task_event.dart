part of 'task_bloc.dart';

sealed class TaskEvent extends Equatable {
  const TaskEvent([this.requestId = 0]);
  final int requestId;

  @override
  List<Object?> get props => [requestId];
}

final class TaskProjectOpened extends TaskEvent {
  const TaskProjectOpened(this.projectId);
  final int projectId;

  @override
  List<Object?> get props => [projectId];
}

/// Loads the open project's tasks again after a change made elsewhere.
final class TaskRefreshed extends TaskEvent {
  const TaskRefreshed();
}

final class TaskFilterChanged extends TaskEvent {
  const TaskFilterChanged(this.filter);
  final TaskFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class TaskCreated extends TaskEvent {
  const TaskCreated(super.requestId, this.projectId, this.draft);
  final int projectId;
  final TaskDraft draft;

  @override
  List<Object?> get props => [requestId, projectId, draft];
}

/// Applies [change] to the task's current values.
final class TaskEdited extends TaskEvent {
  const TaskEdited(super.requestId, this.id, this.change);
  final int id;
  final TaskDraft Function(TaskDraft current) change;

  @override
  List<Object?> get props => [requestId, id, change];
}

/// Moves to a column, directly before [beforeTaskId] or last.
final class TaskMoved extends TaskEvent {
  const TaskMoved(
    super.requestId,
    this.id, {
    required this.columnId,
    this.beforeTaskId,
  });
  final int id;
  final int columnId;
  final int? beforeTaskId;

  @override
  List<Object?> get props => [requestId, id, columnId, beforeTaskId];
}

/// Moves to a sprint (null: backlog), before [beforeTaskId] or last.
final class TaskSprintChanged extends TaskEvent {
  const TaskSprintChanged(
    super.requestId,
    this.id, {
    required this.sprintId,
    this.beforeTaskId,
  });
  final int id;
  final int? sprintId;
  final int? beforeTaskId;

  @override
  List<Object?> get props => [requestId, id, sprintId, beforeTaskId];
}

final class TaskDeleted extends TaskEvent {
  const TaskDeleted(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}

/// Reverses the user's last task change in the open project.
final class TaskUndone extends TaskEvent {
  const TaskUndone(super.requestId);
}
