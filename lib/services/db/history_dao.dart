import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';
import 'package:task_manager/services/db/db_support.dart';
import 'package:task_manager/services/db/tables.dart';
import 'package:task_manager/services/db/tasks_dao.dart';

part 'history_dao.g.dart';

typedef Json = Map<String, dynamic>;

/// Tasks as they were at one moment, by id.
typedef Snapshot = Map<int, ({Task task, Json data})>;

/// Remembers how tasks were before a change, to reverse it.
///
/// Undoing never overwrites newer work: a value is only put back while it is
/// still what the undone change made of it.
@DriftAccessor(
  tables: [
    Projects,
    BoardColumns,
    Members,
    Sprints,
    Tasks,
    Labels,
    TaskLabels,
    Comments,
    TaskLinks,
    ActivityEntries,
    ChecklistItems,
  ],
)
class HistoryDao extends DatabaseAccessor<AppDatabase> with _$HistoryDaoMixin {
  HistoryDao(super.attachedDatabase);

  static const int _maxSteps = 50;

  /// Direct changes since the app was started, oldest first. Kept in
  /// memory: undoing something from last week would only be confusing.
  final List<({int projectId, String label, List<Json> changes})> _steps = [];

  TasksDao get _tasks => attachedDatabase.tasksDao;

  /// Forgets all steps, because the data was replaced.
  void forget() => _steps.clear();

  /// Runs [work], which changes the task [id] or creates one and returns its
  /// id, and remembers how to undo it. With [deletes] everything belonging to
  /// the task is remembered too.
  Future<T> record<T>(
    int? id,
    Future<T> Function() work, {
    bool deletes = false,
  }) async {
    final (
      T result,
      ({List<Json> changes, String label, int projectId})? step,
    ) = await transaction(() async {
      final Set<int> ids = id == null ? {} : await withRelatives({id});
      final Snapshot before = await snapshot(ids, full: deletes);
      final T result = await work();
      final Snapshot after = await snapshot({
        ...ids,
        if (id == null) result as int,
      });
      final List<Json> changes = difference(before, after);
      if (changes.isEmpty) return (result, null);
      final int about = id ?? result as int;
      return (
        result,
        (
          projectId: (after[about] ?? before[about])!.task.projectId,
          label: _describe(before[about]?.task, after[about]?.task),
          changes: changes,
        ),
      );
    });
    if (step != null) {
      _steps.add(step);
      if (_steps.length > _maxSteps) _steps.removeAt(0);
    }
    return result;
  }

  /// Reverses the last remembered change in a project.
  Future<UndoResult?> undoLast(int projectId) async {
    final int i = _steps.lastIndexWhere((s) => s.projectId == projectId);
    if (i < 0) return null;
    final ({List<Json> changes, String label, int projectId}) step = _steps[i];
    final int kept = await restore(step.changes);
    _steps.remove(step);
    return (label: step.label, kept: kept);
  }

  static String _describe(Task? before, Task? after) {
    if (before == null) return 'Create ${after!.key}';
    if (after == null) return 'Delete ${before.key}';
    if (before.columnId != after.columnId) {
      return 'Move ${after.key} to ${after.column.name}';
    }
    if (before.toDraft() == after.toDraft() && before.rank != after.rank) {
      return 'Reorder ${after.key}';
    }
    return 'Edit ${after.key}';
  }

  /// [ids] with all their children: a change of a task can reach those.
  Future<Set<int>> withRelatives(Set<int> ids) async => {
    ...ids,
    ...await (selectOnly(tasks)
          ..addColumns([tasks.id])
          ..where(tasks.parentId.isIn(ids)))
        .map((r) => r.read(tasks.id)!)
        .get(),
  };

  /// The tasks [ids] as they are now. With [full] also what only matters
  /// when a task is brought back from nothing.
  Future<Snapshot> snapshot(Set<int> ids, {bool full = false}) async {
    if (ids.isEmpty) return {};
    final List<Task> found = await _tasks.getByIds(ids);
    final checklists = <int, List<Json>>{};
    for (final ChecklistItemRow row
        in await (select(checklistItems)
              ..where((c) => c.taskId.isIn(ids))
              ..orderBy([(c) => OrderingTerm.asc(c.id)]))
            .get()) {
      checklists.putIfAbsent(row.taskId, () => []).add(row.toJson());
    }
    final result = <int, ({Task task, Json data})>{
      for (final t in found)
        t.id: (
          task: t,
          data: {
            ...t.toDraft().toJson(),
            // In a fixed order, so sets can be compared.
            'labelIds': t.labels.map((l) => l.id).toList()..sort(),
            'checklist': checklists[t.id] ?? const <Json>[],
            'rank': t.rank,
          },
        ),
    };
    if (!full) return result;
    for (final (:task, :data) in result.values) {
      data['full'] = {
        'row': (await (select(
          tasks,
        )..where((t) => t.id.equals(task.id))).getSingle()).toJson(),
        'comments': [
          for (final r in await (select(
            comments,
          )..where((c) => c.taskId.equals(task.id))).get())
            r.toJson(),
        ],
        'links': [
          for (final r
              in await (select(taskLinks)..where(
                    (l) =>
                        l.sourceId.equals(task.id) | l.targetId.equals(task.id),
                  ))
                  .get())
            r.toJson(),
        ],
        'activity': [
          for (final r in await (select(
            activityEntries,
          )..where((a) => a.taskId.equals(task.id))).get())
            r.toJson(),
        ],
      };
    }
    return result;
  }

  /// What changed between two snapshots, as JSON for [restore].
  static List<Json> difference(Snapshot before, Snapshot after) => [
    for (final int id in {...before.keys, ...after.keys})
      if (!_same(
        {...?before[id]?.data}..remove('full'),
        {...?after[id]?.data}..remove('full'),
      ))
        {'id': id, 'before': before[id]?.data, 'after': after[id]?.data},
  ];

  static bool _same(Object? a, Object? b) => jsonEncode(a) == jsonEncode(b);

  /// Reverses [changes] and deletes the comments [commentIds]. Returns how
  /// many of them were left alone because of newer work.
  Future<int> restore(List<Json> changes, {List<int> commentIds = const []}) =>
      transaction(() async {
        // From storage or memory: the same types either way.
        final List<Json> all =
            (jsonDecode(jsonEncode(changes)) as List<dynamic>).cast<Json>();
        var kept = 0;
        await _recreate([
          for (final c in all)
            if (c['after'] == null) c['before'] as Json,
        ]);
        for (final c in all) {
          if (c case {
            'id': final int id,
            'before': final Json before,
            'after': final Json after,
          }) {
            kept += await _putBack(id, before, after);
          }
        }
        await (delete(
          comments,
        )..where((c) => c.id.isIn(commentIds) & c.updatedAt.isNull())).go();
        for (final Json c in all.reversed) {
          if (c case {
            'id': final int id,
            'before': null,
            'after': final Json after,
          }) {
            if (!await _removeCreated(id, after)) kept++;
          }
        }
        return kept;
      });

  /// Brings deleted tasks back with the same key, comments and history.
  Future<void> _recreate(List<Json> deleted) async {
    final List<Json> all = [for (final d in deleted) d['full'] as Json];
    final List<TaskRow> rows =
        [for (final f in all) TaskRow.fromJson(f['row'] as Json)]
          // Parents before their subtasks.
          ..sort(
            (a, b) => (a.type == TaskType.subtask ? 1 : 0).compareTo(
              b.type == TaskType.subtask ? 1 : 0,
            ),
          );
    for (final r in rows) {
      final List<BoardColumnRow> columns =
          await (select(boardColumns)
                ..where((c) => c.projectId.equals(r.projectId))
                ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
              .get();
      if (columns.isEmpty) throw NotFoundException('Project', r.projectId);
      // Its column may have been deleted meanwhile.
      final BoardColumnRow column =
          columns.where((c) => c.id == r.columnId).firstOrNull ??
          columns.firstWhere((c) => c.category == ColumnCategory.todo);
      final bool done = column.category == ColumnCategory.done;
      await into(tasks).insert(
        r.copyWith(
          columnId: column.id,
          resolvedAt: Value(done ? r.resolvedAt ?? nowTimestamp() : null),
          assigneeId: Value(await _ifExists(members, r.assigneeId)),
          reporterId: Value(await _ifExists(members, r.reporterId)),
          sprintId: Value(await _ifExists(sprints, r.sprintId)),
          parentId: Value(await _ifExists(tasks, r.parentId)),
        ),
      );
    }
    for (final d in deleted) {
      final full = d['full'] as Json;
      final int id = (full['row'] as Json)['id'] as int;
      for (final int label in (d['labelIds'] as List<dynamic>).cast<int>()) {
        if (await _ifExists(labels, label) == null) continue;
        await into(taskLabels)
            .insert(TaskLabelsCompanion.insert(taskId: id, labelId: label));
      }
      List<Json> list(Object? raw) => (raw! as List<dynamic>).cast<Json>();
      for (final Json j in list(d['checklist'])) {
        await into(checklistItems).insert(ChecklistItemRow.fromJson(j));
      }
      for (final Json j in list(full['comments'])) {
        final row = TaskCommentRow.fromJson(j);
        await into(comments).insert(
          row.copyWith(authorId: Value(await _ifExists(members, row.authorId))),
        );
      }
      for (final Json j in list(full['activity'])) {
        final row = ActivityEntryRow.fromJson(j);
        await into(activityEntries).insert(
          row.copyWith(memberId: Value(await _ifExists(members, row.memberId))),
        );
      }
      for (final Json j in list(full['links'])) {
        final link = TaskLinkRow.fromJson(j);
        final int other = link.sourceId == id ? link.targetId : link.sourceId;
        if (await _ifExists(tasks, other) == null) continue;
        await into(taskLinks).insert(link, mode: InsertMode.insertOrIgnore);
      }
    }
  }

  /// Puts back the values of a task that are still as the change left them.
  Future<int> _putBack(int id, Json before, Json after) async {
    final ({Task task, Json data})? current = (await snapshot({id}))[id];
    if (current == null) return 1;
    final (Json now, int projectId) = (current.data, current.task.projectId);
    var kept = 0;
    final patch = <String, dynamic>{};
    for (final String key in before.keys) {
      if (key == 'full' || _same(before[key], after[key])) continue;
      if (_same(now[key], after[key]) &&
          await _usable(key, before[key], projectId)) {
        patch[key] = before[key];
      } else if (key != 'rank' && key != 'descriptionText') {
        kept++;
      }
    }
    // The checklist first: it decides whether the task may be done.
    if (patch.remove('checklist') case final List<dynamic> items) {
      await (delete(checklistItems)..where((c) => c.taskId.equals(id))).go();
      for (final Json j in items.cast<Json>()) {
        await into(checklistItems).insert(ChecklistItemRow.fromJson(j));
      }
      await logActivity(
        attachedDatabase,
        taskId: id,
        field: ActivityField.checklist,
        newValue: 'Change undone',
      );
    }
    final rank = patch.remove('rank') as num?;
    if (patch.isNotEmpty) {
      try {
        await _tasks.edit(
          id,
          (d) => TaskDraft.fromJson({...d.toJson(), ...patch}),
        );
      } on DbException {
        // No longer allowed, for example because its parent changed type.
        kept += patch.length;
      }
    }
    if (rank != null) {
      await (update(tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(rank: Value(rank.toDouble())),
      );
    }
    return kept;
  }

  /// Deletes a task made by the undone change, unless it was worked on.
  Future<bool> _removeCreated(int id, Json after) async {
    final Json? now = (await snapshot({id}))[id]?.data;
    if (now == null) return true;
    final bool touched =
        !_same({...now}..remove('rank'), {...after}..remove('rank')) ||
        (await _tasks.getComments(id)).isNotEmpty ||
        (await _tasks.getChildren(id)).isNotEmpty;
    if (!touched) await _tasks.remove(id);
    return !touched;
  }

  /// Whether what [value] refers to still exists.
  Future<bool> _usable(String key, Object? value, int projectId) async =>
      switch (key) {
        'columnId' => await _ifExists(boardColumns, value as int?) != null,
        'assigneeId' =>
          value == null || await _tasks.canBeAssigned(projectId, value as int),
        'reporterId' => await _ifExists(members, value as int?) == value,
        'parentId' => await _ifExists(tasks, value as int?) == value,
        'sprintId' => await _ifExists(sprints, value as int?) == value,
        _ => true,
      };

  /// [id] when [table] has it, otherwise null.
  Future<int?> _ifExists(TableInfo<Table, Object?> table, int? id) async {
    if (id == null) return null;
    final List<QueryRow> found = await customSelect(
      'SELECT 1 FROM ${table.actualTableName} WHERE id = ?',
      variables: [Variable(id)],
    ).get();
    return found.isEmpty ? null : id;
  }
}
