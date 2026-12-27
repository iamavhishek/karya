import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/repositories/project/project_repo.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/projects_dao.dart';

/// [ProjectRepo] backed by the local drift database.
class ProjectRepoImpl implements ProjectRepo {
  ProjectRepoImpl(AppDatabase db) : _dao = db.projectsDao;

  final ProjectsDao _dao;

  @override
  Future<List<Project>> getProjects() => _dao.getProjects();

  @override
  Future<List<int>> getRecentIds() => _dao.getRecentIds();

  @override
  Future<List<BoardColumn>> getColumns(int projectId) =>
      _dao.getColumns(projectId);

  @override
  Future<List<Label>> getLabels(int projectId) => _dao.getLabels(projectId);

  @override
  Future<int> create({
    required String name,
    required String key,
    String description = '',
    int color = 0,
  }) => _dao.add(name: name, key: key, description: description, color: color);

  @override
  Future<void> edit(
    int id, {
    String? name,
    String? key,
    String? description,
    int? color,
  }) => _dao.edit(
    id,
    name: name,
    key: key,
    description: description,
    color: color,
  );

  @override
  Future<void> setArchived(int id, bool archived) =>
      _dao.setArchived(id, archived);

  @override
  Future<void> remove(int id) => _dao.remove(id);

  @override
  Future<int> addColumn(
    int projectId, {
    required String name,
    required ColumnCategory category,
  }) => _dao.addColumn(projectId, name: name, category: category);

  @override
  Future<void> editColumn(int id, {String? name, ColumnCategory? category}) =>
      _dao.editColumn(id, name: name, category: category);

  @override
  Future<void> reorderColumns(int projectId, List<int> orderedIds) =>
      _dao.reorderColumns(projectId, orderedIds);

  @override
  Future<void> removeColumn(int id, {int? moveTasksTo}) =>
      _dao.removeColumn(id, moveTasksTo: moveTasksTo);

  @override
  Future<int> addLabel(
    int projectId, {
    required String name,
    int color = 0,
    String description = '',
  }) => _dao.addLabel(
    projectId,
    name: name,
    color: color,
    description: description,
  );

  @override
  Future<void> editLabel(
    int id, {
    String? name,
    int? color,
    String? description,
  }) => _dao.editLabel(id, name: name, color: color, description: description);

  @override
  Future<void> mergeLabel(int id, {required int intoId}) =>
      _dao.mergeLabel(id, intoId: intoId);

  @override
  Future<void> removeLabel(int id) => _dao.removeLabel(id);
}
