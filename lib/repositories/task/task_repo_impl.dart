import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/models/checklist_item/checklist_item.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/home_overview/home_overview.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/models/task_comment/task_comment.dart';
import 'package:task_manager/models/task_link/task_link.dart';
import 'package:task_manager/repositories/task/task_repo.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/history_dao.dart';
import 'package:task_manager/services/db/tasks_dao.dart';

/// [TaskRepo] backed by the local drift database.
class TaskRepoImpl implements TaskRepo {
  TaskRepoImpl(AppDatabase db) : _dao = db.tasksDao, _history = db.historyDao;

  final TasksDao _dao;
  final HistoryDao _history;

  @override
  Future<List<Task>> getByProject(int projectId) =>
      _dao.getByProject(projectId);

  @override
  Future<HomeOverview> getHome() => _dao.getHome();

  @override
  Future<Task?> getById(int id) => _dao.getById(id);

  @override
  Future<List<Task>> getChildren(int id) => _dao.getChildren(id);

  @override
  Future<List<Task>> getUpcomingReminders() => _dao.getUpcomingReminders();

  @override
  Future<List<TaskComment>> getComments(int taskId) => _dao.getComments(taskId);

  @override
  Future<List<(TaskLink, Task)>> getLinks(int taskId) => _dao.getLinks(taskId);

  @override
  Future<List<ActivityEntry>> getActivity(int taskId) =>
      _dao.getActivity(taskId);

  @override
  Future<List<(ActivityEntry, int, String, String)>> getProjectActivity(
    int projectId,
  ) => _dao.getProjectActivity(projectId);

  @override
  Future<List<Task>> search(String query, {int limit = 50}) =>
      _dao.search(query, limit: limit);

  @override
  Future<int> create(int projectId, TaskDraft draft) =>
      _history.record(null, () => _dao.add(projectId, draft));

  @override
  Future<void> edit(int id, TaskDraft Function(TaskDraft current) change) =>
      _history.record(id, () => _dao.edit(id, change));

  @override
  Future<void> move(int id, {required int columnId, int? beforeTaskId}) =>
      _history.record(
        id,
        () => _dao.move(id, columnId: columnId, beforeTaskId: beforeTaskId),
      );

  @override
  Future<void> moveToSprint(int id, int? sprintId, {int? beforeTaskId}) =>
      _history.record(
        id,
        () => _dao.moveToSprint(id, sprintId, beforeTaskId: beforeTaskId),
      );

  @override
  Future<void> remove(int id) =>
      _history.record(id, () => _dao.remove(id), deletes: true);

  @override
  Future<UndoResult?> undoLast(int projectId) => _history.undoLast(projectId);

  @override
  Future<List<ChecklistItem>> getChecklist(int taskId) =>
      _dao.getChecklist(taskId);

  @override
  Future<int> addChecklistItem(int taskId, String title) =>
      _history.record(taskId, () => _dao.addChecklistItem(taskId, title));

  @override
  Future<void> editChecklistItem(
    int id, {
    String? title,
    bool? done,
    String? evidence,
  }) async => _history.record(
    await _dao.checklistTaskId(id),
    () => _dao.editChecklistItem(
      id,
      title: title,
      done: done,
      evidence: evidence,
    ),
  );

  @override
  Future<void> removeChecklistItem(int id) async => _history.record(
    await _dao.checklistTaskId(id),
    () => _dao.removeChecklistItem(id),
  );

  @override
  Future<int> addComment(int taskId, String body, String bodyText) =>
      _dao.addComment(taskId, body, bodyText);

  @override
  Future<void> editComment(int id, String body, String bodyText) =>
      _dao.editComment(id, body, bodyText);

  @override
  Future<void> removeComment(int id) => _dao.removeComment(id);

  @override
  Future<int> addLink(int sourceId, int targetId, LinkType type) =>
      _dao.addLink(sourceId, targetId, type);

  @override
  Future<void> removeLink(int id) => _dao.removeLink(id);
}
