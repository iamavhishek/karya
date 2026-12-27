import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/models/checklist_item/checklist_item.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/home_overview/home_overview.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/models/task_comment/task_comment.dart';
import 'package:task_manager/models/task_link/task_link.dart';

/// Tasks with their comments, links and history.
///
/// Writes throw `DbException` subtypes from `db_exceptions.dart`.
abstract interface class TaskRepo {
  /// All tasks of a project in rank order.
  Future<List<Task>> getByProject(int projectId);

  /// What is due, changed last and done, over all active projects.
  Future<HomeOverview> getHome();

  /// One task, or null once it is deleted.
  Future<Task?> getById(int id);

  /// Direct children: subtasks, or the tasks of an epic.
  Future<List<Task>> getChildren(int id);

  /// Open tasks with a reminder in the future, soonest first.
  Future<List<Task>> getUpcomingReminders();

  /// What must be true before the task is done.
  Future<List<ChecklistItem>> getChecklist(int taskId);

  Future<List<TaskComment>> getComments(int taskId);

  /// Links from or to the task, each with the task at the other end.
  Future<List<(TaskLink, Task)>> getLinks(int taskId);

  /// Newest first.
  Future<List<ActivityEntry>> getActivity(int taskId);

  /// Latest changes in a project, with the task's id, key and title.
  Future<List<(ActivityEntry, int, String, String)>> getProjectActivity(
    int projectId,
  );

  /// Matches key, title and description in non-archived projects.
  Future<List<Task>> search(String query, {int limit});

  Future<int> create(int projectId, TaskDraft draft);

  /// Applies [change] to the task's current values.
  Future<void> edit(int id, TaskDraft Function(TaskDraft current) change);

  /// Moves to a column, directly before [beforeTaskId] or last.
  Future<void> move(int id, {required int columnId, int? beforeTaskId});

  /// Moves to a sprint (null: backlog), before [beforeTaskId] or last.
  Future<void> moveToSprint(int id, int? sprintId, {int? beforeTaskId});

  /// Deletes the task and its subtasks.
  Future<void> remove(int id);

  /// [body] is Quill Delta JSON, [bodyText] its plain text.
  Future<int> addComment(int taskId, String body, String bodyText);
  Future<void> editComment(int id, String body, String bodyText);
  Future<void> removeComment(int id);

  Future<int> addChecklistItem(int taskId, String title);

  /// Changes the given fields.
  Future<void> editChecklistItem(
    int id, {
    String? title,
    bool? done,
    String? evidence,
  });
  Future<void> removeChecklistItem(int id);

  /// Reverses the user's last task change in a project since the app was
  /// started; null when there is none.
  Future<UndoResult?> undoLast(int projectId);

  Future<int> addLink(int sourceId, int targetId, LinkType type);
  Future<void> removeLink(int id);
}
