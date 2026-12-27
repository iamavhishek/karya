part of 'task_bloc.dart';

final class TaskState extends Equatable implements HasMutationResult {
  TaskState({
    int? projectId,
    bool loaded = false,
    bool failed = false,
    List<Task> tasks = const [],
    TaskFilter filter = const TaskFilter(),
    MutationResult? result,
  }) : this._(
         projectId,
         _TaskViews(tasks, filter),
         result,
         loaded: loaded,
         failed: failed,
       );

  const TaskState._(
    this.projectId,
    this._views,
    this.result, {
    required this.loaded,
    required this.failed,
  });

  final int? projectId;
  final bool loaded;

  /// Whether the last load failed; older data is kept.
  final bool failed;
  final _TaskViews _views;
  @override
  final MutationResult? result;

  /// All tasks of the open project in rank order.
  List<Task> get tasks => _views.tasks;
  TaskFilter get filter => _views.filter;

  /// Tasks matching the filter. The same list until tasks or filter change,
  /// so widgets can select it without rebuilding for nothing.
  List<Task> get visible => _views.visible;

  /// The same list until tasks or filter change.
  List<Task> get epics => _views.epics;

  Task? byId(int? id) => _views.byId[id];

  TaskState copyWith({
    bool? loaded,
    bool? failed,
    List<Task>? tasks,
    TaskFilter? filter,
    MutationResult? result,
  }) => TaskState._(
    projectId,
    tasks == null && filter == null
        ? _views
        : _TaskViews(tasks ?? this.tasks, filter ?? this.filter),
    result ?? this.result,
    loaded: loaded ?? this.loaded,
    failed: failed ?? this.failed,
  );

  @override
  List<Object?> get props => [projectId, loaded, failed, tasks, filter, result];
}

/// Lists derived from the tasks, each computed once when first needed.
class _TaskViews {
  _TaskViews(this.tasks, this.filter);
  final List<Task> tasks;
  final TaskFilter filter;

  late final List<Task> visible = filter.apply(tasks);

  late final List<Task> epics = tasks
      .where((t) => t.type == TaskType.epic)
      .toList();

  late final Map<int, Task> byId = {for (final t in tasks) t.id: t};
}
