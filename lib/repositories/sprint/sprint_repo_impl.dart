import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/repositories/sprint/sprint_repo.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/sprints_dao.dart';

/// [SprintRepo] backed by the local drift database.
class SprintRepoImpl implements SprintRepo {
  SprintRepoImpl(AppDatabase db) : _dao = db.sprintsDao;

  final SprintsDao _dao;

  @override
  Future<List<Sprint>> getByProject(int projectId) =>
      _dao.getByProject(projectId);

  @override
  Future<int> create(int projectId, {String name = '', String goal = ''}) =>
      _dao.add(projectId, name: name, goal: goal);

  @override
  Future<void> edit(int id, {String? name, String? goal}) =>
      _dao.edit(id, name: name, goal: goal);

  @override
  Future<void> start(int id, DateTime start, DateTime end) =>
      _dao.start(id, start, end);

  @override
  Future<void> complete(int id, {int? moveOpenTasksTo}) =>
      _dao.complete(id, moveOpenTasksTo: moveOpenTasksTo);

  @override
  Future<void> remove(int id) => _dao.remove(id);
}
