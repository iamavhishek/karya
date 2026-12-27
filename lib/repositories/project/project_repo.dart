import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/project/project.dart';

/// Projects with their board columns and labels.
///
/// Writes throw `DbException` subtypes from `db_exceptions.dart`.
abstract interface class ProjectRepo {
  /// All projects by name, archived ones included.
  Future<List<Project>> getProjects();

  /// Ids of the active projects worked on last, newest first.
  Future<List<int>> getRecentIds();

  /// Board columns, left to right.
  Future<List<BoardColumn>> getColumns(int projectId);

  Future<List<Label>> getLabels(int projectId);

  /// Creates a project with the default columns.
  Future<int> create({
    required String name,
    required String key,
    String description,
    int color,
  });

  /// Fields left null keep their value.
  Future<void> edit(
    int id, {
    String? name,
    String? key,
    String? description,
    int? color,
  });

  Future<void> setArchived(int id, bool archived);

  /// Deletes the project and everything in it.
  Future<void> remove(int id);

  Future<int> addColumn(
    int projectId, {
    required String name,
    required ColumnCategory category,
  });
  Future<void> editColumn(int id, {String? name, ColumnCategory? category});
  Future<void> reorderColumns(int projectId, List<int> orderedIds);

  /// Tasks in the column go to [moveTasksTo]; without it the column must
  /// be empty.
  Future<void> removeColumn(int id, {int? moveTasksTo});

  Future<int> addLabel(
    int projectId, {
    required String name,
    int color,
    String description,
  });
  Future<void> editLabel(
    int id, {
    String? name,
    int? color,
    String? description,
  });

  /// Puts the label [intoId] on every task that has [id], then deletes [id].
  Future<void> mergeLabel(int id, {required int intoId});
  Future<void> removeLabel(int id);
}
