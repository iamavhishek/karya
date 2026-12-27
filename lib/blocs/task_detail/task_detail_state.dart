part of 'task_detail_bloc.dart';

final class TaskDetailState extends Equatable implements HasMutationResult {
  const TaskDetailState({
    this.loaded = false,
    this.failed = false,
    this.task,
    this.checklist = const [],
    this.children = const [],
    this.comments = const [],
    this.links = const [],
    this.activity = const [],
    this.result,
  });

  final bool loaded;

  /// Whether the last load failed; older data is kept.
  final bool failed;

  /// Null before loading, and when the task does not exist (any more).
  final Task? task;

  /// What must be true before the task is done.
  final List<ChecklistItem> checklist;

  /// Subtasks, or the tasks of an epic.
  final List<Task> children;
  final List<TaskComment> comments;

  /// Links with the task at the other end.
  final List<(TaskLink, Task)> links;
  final List<ActivityEntry> activity;
  @override
  final MutationResult? result;

  TaskDetailState withResult(MutationResult? result, {bool? failed}) =>
      TaskDetailState(
        loaded: loaded,
        failed: failed ?? this.failed,
        task: task,
        checklist: checklist,
        children: children,
        comments: comments,
        links: links,
        activity: activity,
        result: result,
      );

  @override
  List<Object?> get props => [
    loaded,
    failed,
    task,
    checklist,
    children,
    comments,
    links,
    activity,
    result,
  ];
}
