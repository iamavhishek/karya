import 'package:task_manager/models/sprint/sprint.dart';

/// Sprints and their lifecycle.
///
/// Writes throw `DbException` subtypes from `db_exceptions.dart`.
abstract interface class SprintRepo {
  Future<List<Sprint>> getByProject(int projectId);

  /// Adds a planned sprint. An empty [name] becomes "Sprint N".
  Future<int> create(int projectId, {String name, String goal});
  Future<void> edit(int id, {String? name, String? goal});

  /// Only one sprint per project can be active.
  Future<void> start(int id, DateTime start, DateTime end);

  /// Open tasks go to the planned sprint [moveOpenTasksTo], or the backlog.
  Future<void> complete(int id, {int? moveOpenTasksTo});

  /// Planned sprints only; tasks return to the backlog.
  Future<void> remove(int id);
}
