import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/models/task/task_draft.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';
import 'package:task_manager/services/db/db_support.dart';
import 'package:task_manager/services/db/history_dao.dart';
import 'package:task_manager/services/db/tables.dart';
import 'package:task_manager/services/db/tasks_dao.dart';

part 'proposals_dao.g.dart';

/// Ends a trial run, so everything it wrote is rolled back.
class _TrialDone implements Exception {
  const _TrialDone();
}

/// Changes suggested by agents: stored, shown, and applied or reversed as a
/// whole.
@DriftAccessor(
  tables: [
    Projects,
    BoardColumns,
    Members,
    Sprints,
    Labels,
    ChecklistItems,
    Proposals,
    ProposalChanges,
  ],
)
class ProposalsDao extends DatabaseAccessor<AppDatabase>
    with _$ProposalsDaoMixin {
  ProposalsDao(super.attachedDatabase);

  static const int maxChanges = 50;
  static const int maxPending = 20;
  static const int _shownDecided = 20;

  TasksDao get _tasks => attachedDatabase.tasksDao;
  HistoryDao get _history => attachedDatabase.historyDao;

  /// Pending proposals and the latest decided ones, newest first.
  Future<List<Proposal>> getAll() async {
    final List<ProposalRow> pending =
        await (select(proposals)
              ..where((p) => p.status.equalsValue(ProposalStatus.pending))
              ..orderBy([(p) => OrderingTerm.desc(p.id)]))
            .get();
    final List<ProposalRow> decided =
        await (select(proposals)
              ..where((p) => p.status.equalsValue(ProposalStatus.pending).not())
              ..orderBy([(p) => OrderingTerm.desc(p.decidedAt)])
              ..limit(_shownDecided))
            .get();
    final List<ProposalRow> rows = [...pending, ...decided];
    if (rows.isEmpty) return [];
    final List<ProposalChangeRow> changes = await _changes(
      rows.map((r) => r.id),
    );
    final _Names names = await _Names.load(this, changes);
    return [
      for (final r in rows)
        Proposal(
          id: r.id,
          projectId: r.projectId,
          projectName: names.projects[r.projectId] ?? '',
          agent: r.agent,
          summary: r.summary,
          status: r.status,
          createdAt: r.createdAt,
          decidedAt: r.decidedAt,
          changes: _describe(
            changes.where((c) => c.proposalId == r.id).toList(),
            names,
          ),
        ),
    ];
  }

  /// Stores a proposal. It is tried out first and rolled back, so the agent
  /// hears about every rule it breaks now and not when the user accepts.
  Future<int> propose(
    int projectId, {
    required String agent,
    required String summary,
    required List<ChangeInput> changes,
  }) => transaction(() async {
    if (changes.isEmpty) {
      throw const InvalidInputException('A proposal needs at least one change');
    }
    if (changes.length > maxChanges) {
      throw const InvalidInputException(
        'A proposal can have at most $maxChanges changes. Split it up',
      );
    }
    final int waiting = await proposals
        .count(where: (p) => p.status.equalsValue(ProposalStatus.pending))
        .getSingle();
    if (waiting >= maxPending) {
      throw const InvalidInputException(
        'Too many proposals are waiting for the user. Try again later',
      );
    }
    final int id = await into(proposals).insert(
      ProposalsCompanion.insert(
        projectId: projectId,
        agent: requireText(agent, label: 'Agent name', maxLength: 60),
        summary: requireText(summary, label: 'Summary', maxLength: 500),
        createdAt: Value(nowTimestamp()),
      ),
    );
    for (final c in changes) {
      await into(proposalChanges).insert(
        ProposalChangesCompanion.insert(
          proposalId: id,
          action: c.action,
          taskId: Value(c.taskId),
          ref: Value(c.ref),
          data: jsonEncode(c.data),
        ),
      );
    }
    try {
      await transaction(() async {
        await _apply(projectId, agent, await _changes([id]));
        throw const _TrialDone();
      });
    } on _TrialDone {
      // Every change is allowed.
    }
    return id;
  });

  /// Applies the changes [changeIds] of a pending proposal, all or none.
  Future<void> accept(int id, Set<int> changeIds) => transaction(() async {
    final ProposalRow proposal = await _pending(id);
    final List<ProposalChangeRow> all = await _changes([id]);
    final List<ProposalChangeRow> chosen = all
        .where((c) => changeIds.contains(c.id))
        .toList();
    if (chosen.isEmpty) {
      throw const InvalidInputException('Choose at least one change');
    }
    final Json undo = await _apply(proposal.projectId, proposal.agent, chosen);
    await (update(proposalChanges)..where((c) => c.proposalId.equals(id)))
        .write(const ProposalChangesCompanion(accepted: Value(false)));
    await (update(proposalChanges)
          ..where((c) => c.id.isIn(chosen.map((c) => c.id))))
        .write(const ProposalChangesCompanion(accepted: Value(true)));
    await _decide(id, ProposalStatus.accepted, undo: jsonEncode(undo));
  });

  Future<void> reject(int id) => transaction(() async {
    await _pending(id);
    await _decide(id, ProposalStatus.rejected);
  });

  /// Reverses an accepted proposal. What was worked on since stays.
  Future<UndoResult> undo(int id) => transaction(() async {
    final ProposalRow? row = await (select(
      proposals,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) throw NotFoundException('Proposal', id);
    final String? stored = row.undo;
    if (row.status != ProposalStatus.accepted || stored == null) {
      throw const InvalidInputException('There is nothing to undo');
    }
    final data = jsonDecode(stored) as Json;
    final int kept = await _history.restore(
      (data['changes'] as List<dynamic>).cast<Json>(),
      commentIds: (data['comments'] as List<dynamic>).cast<int>(),
    );
    await _decide(id, ProposalStatus.undone);
    return (label: row.summary, kept: kept);
  });

  Future<ProposalRow> _pending(int id) async {
    final ProposalRow? row = await (select(
      proposals,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) throw NotFoundException('Proposal', id);
    if (row.status != ProposalStatus.pending) {
      throw const InvalidInputException('This was already decided');
    }
    return row;
  }

  Future<void> _decide(int id, ProposalStatus status, {String? undo}) =>
      (update(proposals)..where((p) => p.id.equals(id))).write(
        ProposalsCompanion(
          status: Value(status),
          decidedAt: Value(nowTimestamp()),
          undo: Value(undo),
        ),
      );

  Future<List<ProposalChangeRow>> _changes(Iterable<int> proposalIds) =>
      (select(proposalChanges)
            ..where((c) => c.proposalId.isIn(proposalIds))
            ..orderBy([(c) => OrderingTerm.asc(c.id)]))
          .get();

  // -------------------------------------------------------------- applying

  /// Applies [changes] as [agent]; returns what is needed to undo them.
  Future<Json> _apply(
    int projectId,
    String agent,
    List<ProposalChangeRow> changes,
  ) => actingAs(agent, () async {
    final Set<int> touched = await _history.withRelatives(
      changes.map((c) => c.taskId).nonNulls.toSet(),
    );
    final Snapshot before = await _history.snapshot(touched);
    final refs = <String, int>{};
    final newComments = <int>[];
    // Proof first, so a task can be proven and finished in one proposal.
    final List<ProposalChangeRow> ordered = [
      ...changes.where((c) => c.action == ProposalAction.evidence),
      ...changes.where((c) => c.action != ProposalAction.evidence),
    ];
    for (final c in ordered) {
      final data = jsonDecode(c.data) as Json;
      final int? taskId = c.taskId;
      if (taskId != null) {
        final Task? task = await _tasks.getById(taskId);
        if (task == null || task.projectId != projectId) {
          throw NotFoundException('Task', taskId);
        }
      }
      switch (c.action) {
        case ProposalAction.create:
          final int id = await _create(projectId, data, refs);
          touched.add(id);
          if (c.ref case final String ref?) refs[ref] = id;
        case ProposalAction.edit:
          await _tasks.edit(
            taskId!,
            (d) =>
                TaskDraft.fromJson({...d.toJson(), ...data['patch'] as Json}),
          );
        case ProposalAction.comment:
          final text = data['text'] as String;
          newComments.add(
            await _tasks.addComment(taskId!, plainToDelta(text), text),
          );
        case ProposalAction.checklist:
          for (final item in data['items'] as List<dynamic>) {
            await _tasks.addChecklistItem(taskId!, item as String);
          }
        case ProposalAction.evidence:
          await _tasks.editChecklistItem(
            data['itemId'] as int,
            done: true,
            evidence: requireText(
              data['evidence'] as String?,
              label: 'Evidence',
              maxLength: 5000,
            ),
          );
      }
    }
    return {
      'changes': HistoryDao.difference(
        before,
        await _history.snapshot(touched),
      ),
      'comments': newComments,
    };
  });

  Future<int> _create(int projectId, Json data, Map<String, int> refs) async {
    final parentRef = data['parentRef'] as String?;
    if (parentRef != null && !refs.containsKey(parentRef)) {
      throw const InvalidInputException(
        'A new task belongs to another new task that is not included',
      );
    }
    final draft = TaskDraft.fromJson({
      ...data['draft'] as Json,
      if (parentRef != null) 'parentId': refs[parentRef],
    });
    final int id = await _tasks.add(projectId, draft);
    final List<dynamic> items =
        data['checklist'] as List<dynamic>? ?? const <dynamic>[];
    for (final item in items) {
      await _tasks.addChecklistItem(id, item as String);
    }
    if (items.isNotEmpty && (await _tasks.getById(id))?.resolvedAt != null) {
      throw const InvalidInputException(
        'A new task with an open checklist cannot be done already',
      );
    }
    return id;
  }

  // --------------------------------------------------------------- display

  List<ProposedChange> _describe(List<ProposalChangeRow> rows, _Names names) {
    final Map<String, int> refs = {for (final r in rows) ?r.ref: r.id};
    // Subtasks are in the sprint of their parent, also of a suggested one.
    final Map<String, int?> refSprints = {
      for (final r in rows)
        if (r.ref case final String ref)
          ref:
              ((jsonDecode(r.data) as Json)['draft'] as Json?)?['sprintId']
                  as int?,
    };
    return [
      for (final r in rows)
        () {
          final data = jsonDecode(r.data) as Json;
          final Task? task = names.tasks[r.taskId];
          final Json draft = switch (r.action) {
            ProposalAction.create => data['draft'] as Json,
            ProposalAction.edit => data['patch'] as Json,
            _ => const {},
          };
          final Map<String, dynamic> base =
              data['base'] as Json? ?? const <String, dynamic>{};
          final Json? now = task?.toDraft().toJson();
          final isNew = r.action == ProposalAction.create;
          return ProposedChange(
            id: r.id,
            action: r.action,
            taskId: task?.id,
            taskKey: task?.key,
            title: isNew
                ? draft['title'] as String
                : task?.title ?? 'A deleted task',
            type: isNew
                ? TaskType.values.byName(draft['type'] as String)
                : task?.type,
            columnId: draft['columnId'] as int?,
            sprintId: switch (draft) {
              {'type': 'subtask'} =>
                refSprints[data['parentRef']] ??
                    names.tasks[draft['parentId']]?.sprintId,
              {'sprintId': final int? sprint} => sprint,
              _ => task?.sprintId,
            },
            dependsOn: refs[data['parentRef']],
            accepted: r.accepted,
            fields: [
              if (data['parentRef'] case final String ref)
                FieldChange(
                  label: 'Parent',
                  to: rows
                      .where((x) => x.ref == ref)
                      .map((x) => names.draftTitle(x))
                      .join(),
                ),
              for (final MapEntry(:key, :value) in draft.entries)
                if (_labels[key] case final label?)
                  if (!(isNew && (key == 'title' || key == 'type')))
                    FieldChange(
                      label: label,
                      from: isNew
                          ? null
                          // Once decided, what it was at the time.
                          : names.show(
                              key,
                              (r.accepted == null ? now : base)?[key],
                            ),
                      to: names.show(key, value),
                      outdated:
                          !isNew &&
                          r.accepted == null &&
                          jsonEncode(now?[key]) != jsonEncode(base[key]),
                    ),
              if (data['checklist'] case final List<dynamic> items)
                for (final item in items)
                  FieldChange(label: 'Checklist', to: '$item'),
              if (data['items'] case final List<dynamic> items)
                for (final item in items)
                  FieldChange(label: 'Checklist', to: '$item'),
              if (data['text'] case final String text)
                FieldChange(label: 'Comment', to: text),
              if (data case {
                'itemTitle': final String item,
                'evidence': final String evidence,
              })
                FieldChange(label: 'Proof for "$item"', to: evidence),
            ],
          );
        }(),
    ];
  }

  static const Map<String, String> _labels = {
    'title': 'Title',
    'type': 'Type',
    'descriptionText': 'Description',
    'priority': 'Priority',
    'columnId': 'Status',
    'assigneeId': 'Assignee',
    'parentId': 'Parent',
    'sprintId': 'Sprint',
    'storyPoints': 'Story points',
    'dueDate': 'Due date',
    'labelIds': 'Labels',
  };
}

/// Stored rich text for plain [text].
String plainToDelta(String text) => jsonEncode([
  {'insert': '${text.trim()}\n'},
]);

/// Names behind the ids in a list of changes.
class _Names {
  const _Names({
    required this.projects,
    required this.columns,
    required this.sprints,
    required this.labels,
    required this.members,
    required this.tasks,
  });

  static Future<_Names> load(
    ProposalsDao dao,
    List<ProposalChangeRow> changes,
  ) async {
    final List<Json> drafts = [
      for (final c in changes)
        if (jsonDecode(c.data) case final Json d)
          (d['draft'] ?? d['patch'] ?? const <String, dynamic>{}) as Json,
    ];
    final List<Task> found = await dao._tasks.getByIds({
      ...changes.map((c) => c.taskId).nonNulls,
      ...drafts.map((d) => d['parentId'] as int?).nonNulls,
    });
    final Map<int, Task> tasks = {for (final t in found) t.id: t};
    final Set<int> parents = found.map((t) => t.parentId).nonNulls.toSet()
      ..removeAll(tasks.keys);
    for (final Task t in await dao._tasks.getByIds(parents)) {
      tasks[t.id] = t;
    }
    return _Names(
      projects: {
        for (final r in await dao.select(dao.projects).get()) r.id: r.name,
      },
      columns: {
        for (final r in await dao.select(dao.boardColumns).get()) r.id: r.name,
      },
      sprints: {
        for (final r in await dao.select(dao.sprints).get()) r.id: r.name,
      },
      labels: {
        for (final r in await dao.select(dao.labels).get()) r.id: r.name,
      },
      members: {
        for (final r in await dao.select(dao.members).get()) r.id: r.name,
      },
      tasks: tasks,
    );
  }

  final Map<int, String> projects;
  final Map<int, String> columns;
  final Map<int, String> sprints;
  final Map<int, String> labels;
  final Map<int, String> members;
  final Map<int, Task> tasks;

  String draftTitle(ProposalChangeRow row) =>
      ((jsonDecode(row.data) as Json)['draft'] as Json)['title'] as String;

  /// Display text for a draft [value] stored under [key].
  String show(String key, Object? value) => switch (key) {
    'columnId' => columns[value] ?? 'None',
    'sprintId' => sprints[value] ?? 'Backlog',
    'assigneeId' => members[value] ?? 'Unassigned',
    'parentId' => displayParent(tasks[value]?.key, tasks[value]?.title),
    'labelIds' => displayLabels([
      for (final id in value! as List<dynamic>) ?labels[id],
    ]),
    'priority' => TaskPriority.values.byName(value! as String).displayName,
    'type' => TaskType.values.byName(value! as String).displayName,
    'dueDate' => displayDateOrNone(
      value == null ? null : DateTime.parse(value as String),
    ),
    'descriptionText' => displayDescription(value as String?),
    _ => value?.toString() ?? 'None',
  };
}
