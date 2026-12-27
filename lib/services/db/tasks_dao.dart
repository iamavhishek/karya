import 'package:drift/drift.dart';

import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/checklist_item/checklist_item.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/home_overview/home_overview.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/models/task_comment/task_comment.dart';
import 'package:task_manager/models/task_link/task_link.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';
import 'package:task_manager/services/db/db_support.dart';
import 'package:task_manager/services/db/tables.dart';

part 'tasks_dao.g.dart';

/// Tasks with their comments, links and history. All hierarchy, sprint and
/// ordering rules are enforced here.
@DriftAccessor(
  tables: [
    Projects,
    BoardColumns,
    Members,
    ProjectMembers,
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
class TasksDao extends DatabaseAccessor<AppDatabase> with _$TasksDaoMixin {
  TasksDao(super.attachedDatabase);

  static const double _rankStep = 1024;
  static const double _minGap = 1e-6;

  // ----------------------------------------------------------------- reads

  /// All tasks of a project in rank order.
  Future<List<Task>> getByProject(int projectId) =>
      _load((t) => t.projectId.equals(projectId));

  /// Not resolved, in a project that is not archived.
  Expression<bool> _openInActiveProject($TasksTable t) =>
      t.resolvedAt.isNull() &
      t.projectId.isInQuery(
        selectOnly(projects)
          ..addColumns([projects.id])
          ..where(projects.archived.equals(false)),
      );

  /// What is due, changed last and done, over all active projects.
  Future<HomeOverview> getHome() async {
    final DateTime now = nowTimestamp();
    final afterThisWeek = DateTime(now.year, now.month, now.day + 8);
    final List<Task> due = await _load(
      (t) =>
          t.dueDate.isSmallerThanValue(afterThisWeek) & _openInActiveProject(t),
    );
    final List<int> recentIds =
        await (selectOnly(tasks)
              ..addColumns([tasks.id])
              ..where(
                _openInActiveProject(tasks) &
                    tasks.type.equalsValue(TaskType.epic).not(),
              )
              ..orderBy([
                OrderingTerm.desc(tasks.updatedAt),
                OrderingTerm.desc(tasks.id),
              ])
              ..limit(6))
            .map((r) => r.read(tasks.id)!)
            .get();
    final List<Task> recent = await _load((t) => t.id.isIn(recentIds));
    final Expression<int> total = tasks.id.count();
    final Expression<int> done = tasks.resolvedAt.count();
    final Expression<DateTime> changed = tasks.updatedAt.max();
    final List<TypedResult> counts =
        await (selectOnly(tasks)
              ..addColumns([tasks.projectId, total, done, changed])
              ..groupBy([tasks.projectId]))
            .get();
    return HomeOverview(
      due: due..sort((a, b) => a.dueDate!.compareTo(b.dueDate!)),
      recent: recent
        ..sort(
          (a, b) => recentIds.indexOf(a.id).compareTo(recentIds.indexOf(b.id)),
        ),
      progress: {
        for (final r in counts)
          r.read(tasks.projectId)!: ProjectProgress(
            total: r.read(total) ?? 0,
            done: r.read(done) ?? 0,
            lastChange: r.read(changed),
          ),
      },
    );
  }

  /// One task, or null once it is deleted.
  Future<Task?> getById(int id) async =>
      (await _load((t) => t.id.equals(id))).firstOrNull;

  Future<List<Task>> getByIds(Iterable<int> ids) =>
      _load((t) => t.id.isIn(ids));

  Future<List<Task>> getChildren(int parentId) =>
      _load((t) => t.parentId.equals(parentId));

  /// Open tasks with a reminder in the future, soonest first.
  Future<List<Task>> getUpcomingReminders() async {
    final List<Task> found = await _load(
      (t) =>
          t.reminderAt.isBiggerThanValue(nowTimestamp()) &
          _openInActiveProject(t),
    );
    return found..sort((a, b) => a.reminderAt!.compareTo(b.reminderAt!));
  }

  Future<List<TaskComment>> getComments(int taskId) =>
      (select(comments).join([
              leftOuterJoin(members, members.id.equalsExp(comments.authorId)),
            ])
            ..where(comments.taskId.equals(taskId))
            ..orderBy([OrderingTerm.asc(comments.id)]))
          .map(
            (r) => commentFromRow(
              r.readTable(comments),
              r.readTableOrNull(members),
            ),
          )
          .get();

  Future<List<ChecklistItem>> getChecklist(int taskId) =>
      (select(checklistItems)
            ..where((c) => c.taskId.equals(taskId))
            ..orderBy([(c) => OrderingTerm.asc(c.id)]))
          .map(checklistItemFromRow)
          .get();

  /// Links from or to the task, each with the task at the other end.
  Future<List<(TaskLink, Task)>> getLinks(int taskId) async {
    final List<TaskLinkRow> links =
        await (select(taskLinks)
              ..where(
                (l) => l.sourceId.equals(taskId) | l.targetId.equals(taskId),
              )
              ..orderBy([(l) => OrderingTerm.asc(l.id)]))
            .get();
    int other(TaskLinkRow l) => l.sourceId == taskId ? l.targetId : l.sourceId;
    final Map<int, Task> others = {
      for (final t in await _load((t) => t.id.isIn(links.map(other)))) t.id: t,
    };
    return [
      for (final l in links)
        if (others[other(l)] case final task?) (linkFromRow(l), task),
    ];
  }

  /// Newest first.
  Future<List<ActivityEntry>> getActivity(int taskId) =>
      (select(activityEntries).join([_whoDidIt])
            ..where(activityEntries.taskId.equals(taskId))
            ..orderBy([OrderingTerm.desc(activityEntries.id)]))
          .map(
            (r) => activityFromRow(
              r.readTable(activityEntries),
              r.readTableOrNull(members),
            ),
          )
          .get();

  Join<HasResultSet, dynamic> get _whoDidIt =>
      leftOuterJoin(members, members.id.equalsExp(activityEntries.memberId));

  /// Latest changes in a project, with the task's id, key and title.
  Future<List<(ActivityEntry, int, String, String)>> getProjectActivity(
    int projectId, {
    int limit = 40,
  }) =>
      (select(activityEntries).join([
              innerJoin(tasks, tasks.id.equalsExp(activityEntries.taskId)),
              innerJoin(projects, projects.id.equalsExp(tasks.projectId)),
              _whoDidIt,
            ])
            ..where(tasks.projectId.equals(projectId))
            ..orderBy([OrderingTerm.desc(activityEntries.id)])
            ..limit(limit))
          .map((r) {
            final TaskRow task = r.readTable(tasks);
            return (
              activityFromRow(
                r.readTable(activityEntries),
                r.readTableOrNull(members),
              ),
              task.id,
              '${r.readTable(projects).key}-${task.number}',
              task.title,
            );
          })
          .get();

  /// Matches key, title and description text in non-archived projects.
  /// Key matches come first, then the most recently changed.
  Future<List<Task>> search(String query, {int limit = 50}) async {
    final String text = query.trim();
    if (text.isEmpty) return [];
    final String escaped = text.replaceAllMapped(
      RegExp(r'[\\%_]'),
      (m) => '\\${m[0]}',
    );
    final List<int> ids = await customSelect(
      "SELECT t.id FROM tasks t JOIN projects p ON p.id = t.project_id "
      "WHERE p.archived = 0 AND (p.key || '-' || t.number LIKE ?1 ESCAPE '\\' "
      "OR t.title LIKE ?2 ESCAPE '\\' "
      "OR t.description_text LIKE ?2 ESCAPE '\\') "
      "ORDER BY (p.key || '-' || t.number = ?3 COLLATE NOCASE) DESC, "
      "(p.key || '-' || t.number LIKE ?1 ESCAPE '\\') DESC, "
      "t.updated_at DESC, t.id DESC LIMIT ?4",
      variables: [
        Variable('$escaped%'),
        Variable('%$escaped%'),
        Variable(text),
        Variable(limit),
      ],
      readsFrom: {tasks, projects},
    ).map((r) => r.read<int>('id')).get();
    final Map<int, Task> byId = {
      for (final t in await _load((t) => t.id.isIn(ids))) t.id: t,
    };
    return [for (final id in ids) ?byId[id]];
  }

  // ---------------------------------------------------------------- writes

  /// Creates a task at the end of the project and returns its id.
  Future<int> add(int projectId, TaskDraft draft) => transaction(() async {
    final ProjectRow? project = await (select(
      projects,
    )..where((p) => p.id.equals(projectId))).getSingleOrNull();
    if (project == null) throw NotFoundException('Project', projectId);
    final DateTime at = nowTimestamp();
    final int? sprintId = await _checkHierarchy(projectId, draft);
    final BoardColumnRow column = await _checkColumn(projectId, draft.columnId);
    await _checkReferences(projectId, draft);
    final int id = await into(tasks).insert(
      TasksCompanion.insert(
        projectId: projectId,
        number: project.nextTaskNumber,
        type: draft.type,
        title: requireText(draft.title, label: 'Title', maxLength: 255),
        description: Value(draft.description),
        descriptionText: Value(draft.descriptionText.trim()),
        columnId: column.id,
        priority: Value(draft.priority),
        assigneeId: Value(draft.assigneeId),
        reporterId: Value(draft.reporterId ?? attachedDatabase.meId),
        parentId: Value(draft.parentId),
        sprintId: Value(sprintId),
        storyPoints: Value(draft.storyPoints),
        dueDate: Value(draft.dueDate),
        reminderAt: Value(draft.reminderAt),
        rank: await _rankBefore(projectId, null),
        createdAt: Value(at),
        updatedAt: Value(at),
        resolvedAt: Value(column.category == ColumnCategory.done ? at : null),
      ),
    );
    await (update(projects)..where((p) => p.id.equals(projectId))).write(
      ProjectsCompanion(nextTaskNumber: Value(project.nextTaskNumber + 1)),
    );
    await _setLabels(id, draft.labelIds);
    await _log(id, ActivityField.created, null, null, at);
    return id;
  });

  /// Applies [change] to the task's current values, so edits to different
  /// fields never overwrite each other. Logs every field that changed.
  Future<void> edit(int id, TaskDraft Function(TaskDraft current) change) =>
      transaction(() async {
        final Task? old = (await _load((t) => t.id.equals(id))).firstOrNull;
        if (old == null) throw NotFoundException('Task', id);
        final TaskDraft before = old.toDraft();
        final TaskDraft next = change(before);
        final String title = requireText(
          next.title,
          label: 'Title',
          maxLength: 255,
        );
        final DateTime at = nowTimestamp();

        if (next.type != old.type) await _checkChildren(id, next.type);
        final BoardColumnRow column = await _checkColumn(
          old.projectId,
          next.columnId ?? old.columnId,
        );
        await _checkReferences(old.projectId, next, before);
        int? sprintId = await _checkHierarchy(
          old.projectId,
          next,
          selfId: id,
          currentSprintId: old.sprintId,
        );
        if (old.resolvedAt == null && column.category == ColumnCategory.done) {
          _requireChecklistDone(old);
        }
        final bool reopened =
            old.resolvedAt != null && column.category != ColumnCategory.done;
        if (reopened) sprintId = await _openSprintOrNull(sprintId);

        final log = <(ActivityField, String?, String?)>[
          if (title != old.title) (ActivityField.title, old.title, title),
          if (next.type != old.type)
            (ActivityField.type, old.type.displayName, next.type.displayName),
          if (next.description != old.description)
            (
              ActivityField.description,
              displayDescription(old.descriptionText),
              displayDescription(next.descriptionText),
            ),
          if (column.id != old.columnId)
            (ActivityField.status, old.column.name, column.name),
          if (next.priority != old.priority)
            (
              ActivityField.priority,
              old.priority.displayName,
              next.priority.displayName,
            ),
          if (next.assigneeId != old.assigneeId)
            (
              ActivityField.assignee,
              old.assignee?.name ?? 'Unassigned',
              await _memberName(next.assigneeId) ?? 'Unassigned',
            ),
          if (next.reporterId != old.reporterId)
            (
              ActivityField.reporter,
              old.reporter?.name ?? 'None',
              await _memberName(next.reporterId) ?? 'None',
            ),
          if (next.parentId != old.parentId)
            (
              ActivityField.parent,
              displayParent(old.parentKey, old.parentTitle),
              await _parentName(next.parentId),
            ),
          if (next.storyPoints != old.storyPoints)
            (
              ActivityField.storyPoints,
              displayPoints(old.storyPoints),
              displayPoints(next.storyPoints),
            ),
          if (next.dueDate != old.dueDate)
            (
              ActivityField.dueDate,
              displayDateOrNone(old.dueDate),
              displayDateOrNone(next.dueDate),
            ),
          if (next.reminderAt != old.reminderAt)
            (
              ActivityField.reminder,
              displayDateTimeOrNone(old.reminderAt),
              displayDateTimeOrNone(next.reminderAt),
            ),
        ];
        final bool labelsChanged = !_sameIds(next.labelIds, before.labelIds);
        if (labelsChanged) {
          await _setLabels(id, next.labelIds);
          final List<LabelRow> names = await (select(
            labels,
          )..where((l) => l.id.isIn(next.labelIds))).get();
          log.add((
            ActivityField.labels,
            displayLabels(old.labels.map((l) => l.name)),
            displayLabels(names.map((l) => l.name)),
          ));
        }
        if (log.isNotEmpty) {
          await (update(tasks)..where((t) => t.id.equals(id))).write(
            TasksCompanion(
              title: Value(title),
              type: Value(next.type),
              description: Value(next.description),
              descriptionText: Value(next.descriptionText.trim()),
              columnId: Value(column.id),
              priority: Value(next.priority),
              assigneeId: Value(next.assigneeId),
              reporterId: Value(next.reporterId),
              parentId: Value(next.parentId),
              storyPoints: Value(next.storyPoints),
              dueDate: Value(next.dueDate),
              reminderAt: Value(next.reminderAt),
              updatedAt: Value(at),
              resolvedAt: Value(_resolved(old.resolvedAt, column, at)),
            ),
          );
          for (final (field, from, to) in log) {
            await _log(id, field, from, to, at);
          }
        }
        if (sprintId != old.sprintId) {
          await assignSprint([await _row(id)], sprintId);
        }
      });

  /// Moves a task to [columnId], directly before [beforeTaskId] or last.
  Future<void> move(int id, {required int columnId, int? beforeTaskId}) =>
      transaction(() async {
        final TaskRow task = await _row(id);
        if (task.columnId != columnId) {
          await edit(id, (d) => d.copyWith(columnId: columnId));
        }
        await _place(task, beforeTaskId);
      });

  /// Moves a task to a sprint (null: backlog), directly before
  /// [beforeTaskId] or last.
  Future<void> moveToSprint(int id, int? sprintId, {int? beforeTaskId}) =>
      transaction(() async {
        final TaskRow task = await _row(id);
        if (task.type == TaskType.subtask) {
          throw const InvalidInputException(
            'A subtask is always in the sprint of its parent',
          );
        }
        if (task.sprintId != sprintId) {
          await edit(id, (d) => d.copyWith(sprintId: sprintId));
        }
        await _place(task, beforeTaskId);
      });

  /// Sets the sprint of [rows] and their subtasks, with history. Callers
  /// have already checked the sprint.
  Future<void> assignSprint(List<TaskRow> rows, int? sprintId) async {
    if (rows.isEmpty) return;
    final DateTime at = nowTimestamp();
    final Map<int, String> names = {
      for (final s in await select(sprints).get()) s.id: s.name,
    };
    final List<TaskRow> children =
        await (select(tasks)..where(
              (t) =>
                  t.parentId.isIn(rows.map((r) => r.id)) &
                  t.type.equalsValue(TaskType.subtask),
            ))
            .get();
    for (final row in [...rows, ...children]) {
      if (row.sprintId == sprintId) continue;
      await (update(tasks)..where((t) => t.id.equals(row.id))).write(
        TasksCompanion(sprintId: Value(sprintId), updatedAt: Value(at)),
      );
      await _log(
        row.id,
        ActivityField.sprint,
        displaySprint(names[row.sprintId]),
        displaySprint(names[sprintId]),
        at,
      );
    }
  }

  /// Deletes a task and its subtasks. Tasks in a deleted epic stay.
  Future<void> remove(int id) => transaction(() async {
    await _row(id);
    await (delete(tasks)..where(
          (t) => t.parentId.equals(id) & t.type.equalsValue(TaskType.subtask),
        ))
        .go();
    await (delete(tasks)..where((t) => t.id.equals(id))).go();
  });

  Future<int> addChecklistItem(int taskId, String title) => transaction(
    () async {
      await _row(taskId);
      final String clean = requireText(
        title,
        label: 'Checklist item',
        maxLength: 255,
      );
      final int id = await into(checklistItems)
          .insert(ChecklistItemsCompanion.insert(taskId: taskId, title: clean));
      await _logChecklist(taskId, 'Added "$clean"');
      return id;
    },
  );

  /// Changes the given fields. New evidence is credited to the agent that is
  /// writing, or to nobody for a person.
  Future<void> editChecklistItem(
    int id, {
    String? title,
    bool? done,
    String? evidence,
  }) => transaction(() async {
    final ChecklistItemRow old = await _checklistRow(id);
    final String? clean = title == null
        ? null
        : requireText(title, label: 'Checklist item', maxLength: 255);
    final String? proof = evidence?.trim();
    await (update(checklistItems)..where((c) => c.id.equals(id))).write(
      ChecklistItemsCompanion(
        title: Value.absentIfNull(clean),
        done: Value.absentIfNull(done),
        evidence: Value.absentIfNull(proof),
        evidenceBy: proof == null || proof == old.evidence
            ? const Value.absent()
            : Value(proof.isEmpty ? null : currentActor),
      ),
    );
    final String name = clean ?? old.title;
    if (done != null && done != old.done) {
      await _logChecklist(
        old.taskId,
        done ? 'Ticked "$name"' : 'Reopened "$name"',
      );
    } else if (proof != null && proof != old.evidence) {
      await _logChecklist(old.taskId, 'Proof changed for "$name"');
    } else if (name != old.title) {
      await _logChecklist(old.taskId, 'Renamed "${old.title}" to "$name"');
    }
  });

  Future<void> removeChecklistItem(int id) => transaction(() async {
    final ChecklistItemRow old = await _checklistRow(id);
    await (delete(checklistItems)..where((c) => c.id.equals(id))).go();
    await _logChecklist(old.taskId, 'Removed "${old.title}"');
  });

  /// Task a checklist item belongs to.
  Future<int> checklistTaskId(int itemId) async =>
      (await _checklistRow(itemId)).taskId;

  Future<ChecklistItemRow> _checklistRow(int id) async =>
      await (select(
        checklistItems,
      )..where((c) => c.id.equals(id))).getSingleOrNull() ??
      (throw NotFoundException('Checklist item', id));

  Future<void> _logChecklist(int taskId, String text) =>
      _log(taskId, ActivityField.checklist, null, text, nowTimestamp());

  Future<int> addComment(int taskId, String body, String bodyText) async {
    await _row(taskId);
    return into(comments).insert(
      CommentsCompanion.insert(
        taskId: taskId,
        body: body,
        bodyText: requireText(bodyText, label: 'Comment', maxLength: 100000),
        authorId: Value(currentActor == null ? attachedDatabase.meId : null),
        agent: Value(currentActor),
      ),
    );
  }

  Future<void> editComment(int id, String body, String bodyText) =>
      (update(comments)..where((c) => c.id.equals(id))).write(
        CommentsCompanion(
          body: Value(body),
          bodyText: Value(
            requireText(bodyText, label: 'Comment', maxLength: 100000),
          ),
          updatedAt: Value(nowTimestamp()),
        ),
      );

  Future<void> removeComment(int id) =>
      (delete(comments)..where((c) => c.id.equals(id))).go();

  Future<int> addLink(int sourceId, int targetId, LinkType type) =>
      transaction(() async {
        if (sourceId == targetId) {
          throw const InvalidInputException('A task cannot link to itself');
        }
        await _row(sourceId);
        await _row(targetId);
        final List<TaskLinkRow> existing =
            await (select(taskLinks)..where(
                  (l) =>
                      l.type.equalsValue(type) &
                      ((l.sourceId.equals(sourceId) &
                              l.targetId.equals(targetId)) |
                          (l.sourceId.equals(targetId) &
                              l.targetId.equals(sourceId))),
                ))
                .get();
        if (existing.isNotEmpty) {
          throw const InvalidInputException('These tasks are already linked');
        }
        return into(taskLinks).insert(
          TaskLinksCompanion.insert(
            sourceId: sourceId,
            targetId: targetId,
            type: type,
          ),
        );
      });

  Future<void> removeLink(int id) =>
      (delete(taskLinks)..where((l) => l.id.equals(id))).go();

  // --------------------------------------------------------------- loading

  /// Tasks matching [where] in rank order with their display data, using a
  /// fixed number of queries.
  Future<List<Task>> _load(
    Expression<bool> Function($TasksTable t) where,
  ) async {
    final List<TaskRow> rows =
        await (select(tasks)
              ..where(where)
              ..orderBy([
                (t) => OrderingTerm.asc(t.rank),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    if (rows.isEmpty) return [];
    final Set<int> projectIds = rows.map((r) => r.projectId).toSet();
    final Map<int, String> keys = {
      for (final p in await (select(
        projects,
      )..where((p) => p.id.isIn(projectIds))).get())
        p.id: p.key,
    };
    final columnsById = <int, BoardColumn>{
      for (final c in await (select(
        boardColumns,
      )..where((c) => c.projectId.isIn(projectIds))).get())
        c.id: columnFromRow(c),
    };
    final membersById = <int, Member>{
      for (final m in await select(members).get()) m.id: memberFromRow(m),
    };
    final labelsByTask = <int, List<Label>>{};
    final List<TypedResult> labelRows =
        await (select(taskLabels).join([
                innerJoin(labels, labels.id.equalsExp(taskLabels.labelId)),
              ])
              ..where(labels.projectId.isIn(projectIds))
              ..orderBy([OrderingTerm.asc(labels.name)]))
            .get();
    for (final r in labelRows) {
      labelsByTask
          .putIfAbsent(r.readTable(taskLabels).taskId, () => [])
          .add(labelFromRow(r.readTable(labels)));
    }
    final Set<int> parentIds = rows.map((r) => r.parentId).nonNulls.toSet();
    final Map<int, TaskRow> parents = {
      for (final p in await (select(
        tasks,
      )..where((t) => t.id.isIn(parentIds))).get())
        p.id: p,
    };
    final Expression<int> total = tasks.id.count();
    final Expression<int> done = tasks.resolvedAt.count();
    final Map<int?, (int, int)> counts = {
      for (final r
          in await (selectOnly(tasks)
                ..addColumns([tasks.parentId, total, done])
                ..where(
                  tasks.projectId.isIn(projectIds) &
                      tasks.type.equalsValue(TaskType.subtask),
                )
                ..groupBy([tasks.parentId]))
              .get())
        r.read(tasks.parentId): (r.read(total) ?? 0, r.read(done) ?? 0),
    };
    final Expression<int> items = checklistItems.id.count();
    final Expression<int> ticked = checklistItems.id.count(
      filter: checklistItems.done,
    );
    final Map<int, (int, int)> checklists = {
      for (final r
          in await (selectOnly(checklistItems).join([
                  innerJoin(
                    tasks,
                    tasks.id.equalsExp(checklistItems.taskId),
                    useColumns: false,
                  ),
                ])
                ..addColumns([checklistItems.taskId, items, ticked])
                ..where(tasks.projectId.isIn(projectIds))
                ..groupBy([checklistItems.taskId]))
              .get())
        r.read(checklistItems.taskId)!: (
          r.read(items) ?? 0,
          r.read(ticked) ?? 0,
        ),
    };
    return [
      for (final r in rows)
        Task(
          id: r.id,
          projectId: r.projectId,
          number: r.number,
          key: '${keys[r.projectId]}-${r.number}',
          type: r.type,
          title: r.title,
          description: r.description,
          descriptionText: r.descriptionText,
          columnId: r.columnId,
          column: columnsById[r.columnId]!,
          priority: r.priority,
          assigneeId: r.assigneeId,
          assignee: membersById[r.assigneeId],
          reporterId: r.reporterId,
          reporter: membersById[r.reporterId],
          parentId: r.parentId,
          parentKey: parents[r.parentId] == null
              ? null
              : '${keys[r.projectId]}-${parents[r.parentId]!.number}',
          parentTitle: parents[r.parentId]?.title,
          subtaskCount: counts[r.id]?.$1 ?? 0,
          subtaskDoneCount: counts[r.id]?.$2 ?? 0,
          checklistCount: checklists[r.id]?.$1 ?? 0,
          checklistDoneCount: checklists[r.id]?.$2 ?? 0,
          sprintId: r.sprintId,
          labels: labelsByTask[r.id] ?? const [],
          storyPoints: r.storyPoints,
          dueDate: r.dueDate,
          reminderAt: r.reminderAt,
          rank: r.rank,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
          resolvedAt: r.resolvedAt,
        ),
    ];
  }

  Future<TaskRow> _row(int id) async =>
      await (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull() ??
      (throw NotFoundException('Task', id));

  // ----------------------------------------------------------------- rules

  /// Checks parent and sprint of [draft]; returns the sprint to store.
  Future<int?> _checkHierarchy(
    int projectId,
    TaskDraft draft, {
    int? selfId,
    int? currentSprintId,
  }) async {
    final int? parentId = draft.parentId;
    TaskRow? parent;
    if (parentId != null) {
      parent = await _row(parentId);
      if (parent.projectId != projectId || parentId == selfId) {
        throw const InvalidInputException('This parent cannot be used');
      }
    }
    switch (draft.type) {
      case TaskType.epic:
        if (parent != null) {
          throw const InvalidInputException('An epic cannot have a parent');
        }
        return null;
      case TaskType.subtask:
        if (parent == null) {
          throw const InvalidInputException('A subtask needs a parent task');
        }
        if (parent.type == TaskType.epic || parent.type == TaskType.subtask) {
          throw const InvalidInputException(
            'The parent of a subtask must be a story, task or bug',
          );
        }
        return parent.sprintId;
      case TaskType.story || TaskType.task || TaskType.bug:
        if (parent != null && parent.type != TaskType.epic) {
          throw const InvalidInputException('The parent must be an epic');
        }
    }
    final int? sprintId = draft.sprintId;
    if (sprintId != null && sprintId != currentSprintId) {
      final SprintRow? sprint = await (select(
        sprints,
      )..where((s) => s.id.equals(sprintId))).getSingleOrNull();
      if (sprint == null || sprint.projectId != projectId) {
        throw NotFoundException('Sprint', sprintId);
      }
      if (sprint.state == SprintState.completed) {
        throw const SprintStateException('This sprint is completed');
      }
    }
    return sprintId;
  }

  /// A type change must keep existing children valid.
  Future<void> _checkChildren(int id, TaskType next) async {
    final List<TaskRow> children = await (select(
      tasks,
    )..where((t) => t.parentId.equals(id))).get();
    if (children.isEmpty) return;
    final bool hasSubtasks = children.any((c) => c.type == TaskType.subtask);
    final bool valid = hasSubtasks
        ? next != TaskType.epic && next != TaskType.subtask
        : next == TaskType.epic;
    if (!valid) {
      throw InvalidInputException(
        hasSubtasks
            ? 'Remove the subtasks before changing to this type'
            : 'Remove the tasks from this epic before changing its type',
      );
    }
  }

  /// The column, or the project's first to-do column when null.
  Future<BoardColumnRow> _checkColumn(int projectId, int? columnId) async {
    final List<BoardColumnRow> all =
        await (select(boardColumns)
              ..where((c) => c.projectId.equals(projectId))
              ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
            .get();
    final BoardColumnRow? found = all
        .where(
          (c) => columnId == null
              ? c.category == ColumnCategory.todo
              : c.id == columnId,
        )
        .firstOrNull;
    return found ?? (throw NotFoundException('Column', columnId ?? 0));
  }

  /// Whether new tasks in the project can go to this person.
  Future<bool> canBeAssigned(int projectId, int memberId) async {
    final List<TypedResult> found =
        await (select(projectMembers).join([
              innerJoin(members, members.id.equalsExp(projectMembers.memberId)),
            ])..where(
              projectMembers.projectId.equals(projectId) &
                  projectMembers.memberId.equals(memberId) &
                  projectMembers.role.equalsValue(MemberRole.viewer).not() &
                  members.active,
            ))
            .get();
    return found.isNotEmpty;
  }

  /// People only need access when they are newly chosen: someone who left
  /// may stay on a task while other fields change.
  Future<void> _checkReferences(
    int projectId,
    TaskDraft draft, [
    TaskDraft? before,
  ]) async {
    final int? points = draft.storyPoints;
    if (points != null && (points < 0 || points > 999)) {
      throw const InvalidInputException('Points must be between 0 and 999');
    }
    final int? assigneeId = draft.assigneeId;
    if (assigneeId != null && assigneeId != before?.assigneeId) {
      final String? name = await _memberName(assigneeId);
      if (name == null) throw NotFoundException('Person', assigneeId);
      if (!await canBeAssigned(projectId, assigneeId)) {
        throw InvalidInputException(
          '$name cannot get tasks in this project. Change their access in '
          'the project settings',
        );
      }
    }
    final int? reporterId = draft.reporterId;
    if (reporterId != null &&
        reporterId != before?.reporterId &&
        await _memberName(reporterId) == null) {
      throw NotFoundException('Person', reporterId);
    }
    final Set<int> ids = draft.labelIds.toSet();
    final List<LabelRow> found = await (select(
      labels,
    )..where((l) => l.id.isIn(ids) & l.projectId.equals(projectId))).get();
    if (found.length != ids.length) {
      throw const InvalidInputException('A label no longer exists');
    }
  }

  /// Done means everything on the checklist is true.
  void _requireChecklistDone(Task task) {
    final int open = task.checklistCount - task.checklistDoneCount;
    if (open == 0) return;
    throw InvalidInputException(
      'Finish the checklist of ${task.key} first: '
      '$open ${open == 1 ? 'item is' : 'items are'} still open',
    );
  }

  /// A reopened task leaves its completed sprint, so it shows up again.
  Future<int?> _openSprintOrNull(int? sprintId) async {
    if (sprintId == null) return null;
    final SprintRow? sprint = await (select(
      sprints,
    )..where((s) => s.id.equals(sprintId))).getSingleOrNull();
    return sprint?.state == SprintState.completed ? null : sprintId;
  }

  DateTime? _resolved(DateTime? old, BoardColumnRow column, DateTime at) =>
      column.category == ColumnCategory.done ? old ?? at : null;

  // -------------------------------------------------------------- ordering

  Future<void> _place(TaskRow task, int? beforeTaskId) async {
    if (beforeTaskId == task.id) return;
    final double rank = await _rankBefore(
      task.projectId,
      beforeTaskId,
      movingId: task.id,
    );
    await (update(tasks)..where((t) => t.id.equals(task.id))).write(
      TasksCompanion(rank: Value(rank)),
    );
  }

  /// A rank directly before [beforeId], or after every task when null.
  Future<double> _rankBefore(
    int projectId,
    int? beforeId, {
    int? movingId,
  }) async {
    Future<List<(int, double)>> ranks() async {
      final JoinedSelectStatement<$TasksTable, TaskRow> query =
          selectOnly(tasks)
            ..addColumns([tasks.id, tasks.rank])
            ..where(tasks.projectId.equals(projectId))
            ..orderBy([
              OrderingTerm.asc(tasks.rank),
              OrderingTerm.asc(tasks.id),
            ]);
      return [
        for (final r in await query.get())
          if (r.read(tasks.id) != movingId)
            (r.read(tasks.id)!, r.read(tasks.rank)!),
      ];
    }

    List<(int, double)> all = await ranks();
    if (beforeId == null) return all.isEmpty ? 0 : all.last.$2 + _rankStep;
    int i = all.indexWhere((r) => r.$1 == beforeId);
    if (i < 0) throw NotFoundException('Task', beforeId);
    if (i == 0) return all.first.$2 - _rankStep;
    if (all[i].$2 - all[i - 1].$2 < _minGap) {
      for (final (n, (id, _)) in all.indexed) {
        await (update(tasks)..where((t) => t.id.equals(id))).write(
          TasksCompanion(rank: Value(n * _rankStep)),
        );
      }
      all = await ranks();
      i = all.indexWhere((r) => r.$1 == beforeId);
    }
    return (all[i - 1].$2 + all[i].$2) / 2;
  }

  // --------------------------------------------------------------- helpers

  Future<void> _setLabels(int taskId, List<int> ids) async {
    await (delete(taskLabels)..where((l) => l.taskId.equals(taskId))).go();
    for (final int id in ids.toSet()) {
      await into(taskLabels)
          .insert(TaskLabelsCompanion.insert(taskId: taskId, labelId: id));
    }
  }

  static bool _sameIds(List<int> a, List<int> b) =>
      a.toSet().length == b.toSet().length && a.toSet().containsAll(b);

  Future<String?> _memberName(int? id) async => id == null
      ? null
      : (await (select(
          members,
        )..where((m) => m.id.equals(id))).getSingleOrNull())?.name;

  Future<String> _parentName(int? id) async {
    final Task? parent = id == null
        ? null
        : (await _load((t) => t.id.equals(id))).firstOrNull;
    return displayParent(parent?.key, parent?.title);
  }

  Future<void> _log(
    int taskId,
    ActivityField field,
    String? from,
    String? to,
    DateTime at,
  ) => logActivity(
    attachedDatabase,
    taskId: taskId,
    field: field,
    oldValue: from,
    newValue: to,
    createdAt: at,
  );
}
