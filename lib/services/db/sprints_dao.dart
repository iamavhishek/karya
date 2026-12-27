import 'package:drift/drift.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';
import 'package:task_manager/services/db/db_support.dart';
import 'package:task_manager/services/db/tables.dart';

part 'sprints_dao.g.dart';

/// Sprints and their lifecycle: planned, active, completed.
@DriftAccessor(tables: [Sprints, Tasks, Projects, ActivityEntries])
class SprintsDao extends DatabaseAccessor<AppDatabase> with _$SprintsDaoMixin {
  SprintsDao(super.attachedDatabase);

  Future<List<Sprint>> getByProject(int projectId) =>
      (select(sprints)
            ..where((s) => s.projectId.equals(projectId))
            ..orderBy([(s) => OrderingTerm.asc(s.id)]))
          .map(sprintFromRow)
          .get();

  /// Adds a planned sprint. An empty [name] becomes "Sprint N".
  Future<int> add(int projectId, {String name = '', String goal = ''}) =>
      transaction(() async {
        final ProjectRow? project = await (select(
          projects,
        )..where((p) => p.id.equals(projectId))).getSingleOrNull();
        if (project == null) throw NotFoundException('Project', projectId);
        final List<SprintRow> count = await (select(
          sprints,
        )..where((s) => s.projectId.equals(projectId))).get();
        return into(sprints).insert(
          SprintsCompanion.insert(
            projectId: projectId,
            name: requireText(
              name.trim().isEmpty ? 'Sprint ${count.length + 1}' : name,
              label: 'Sprint name',
              maxLength: 60,
            ),
            goal: Value(goal.trim()),
          ),
        );
      });

  Future<void> edit(int id, {String? name, String? goal}) async {
    await _sprint(id);
    await _write(
      id,
      SprintsCompanion(
        name: Value.absentIfNull(
          name == null
              ? null
              : requireText(name, label: 'Sprint name', maxLength: 60),
        ),
        goal: Value.absentIfNull(goal?.trim()),
      ),
    );
  }

  /// Starts a planned sprint. Only one sprint per project can be active.
  Future<void> start(int id, DateTime start, DateTime end) =>
      transaction(() async {
        final SprintRow sprint = await _sprint(id);
        if (sprint.state != SprintState.planned) {
          throw const SprintStateException('This sprint was already started');
        }
        if (!end.isAfter(start)) {
          throw const InvalidInputException(
            'The end date must be after the start date',
          );
        }
        final List<SprintRow> active =
            await (select(sprints)..where(
                  (s) =>
                      s.projectId.equals(sprint.projectId) &
                      s.state.equalsValue(SprintState.active),
                ))
                .get();
        if (active.isNotEmpty) {
          throw const SprintStateException('Complete the active sprint first');
        }
        await _write(
          id,
          SprintsCompanion(
            state: const Value(SprintState.active),
            startDate: Value(start),
            endDate: Value(end),
          ),
        );
      });

  /// Completes the active sprint. Open tasks go to the planned sprint
  /// [moveOpenTasksTo], or the backlog when null; done tasks stay.
  Future<void> complete(int id, {int? moveOpenTasksTo}) =>
      transaction(() async {
        final SprintRow sprint = await _sprint(id);
        if (sprint.state != SprintState.active) {
          throw const SprintStateException('This sprint is not active');
        }
        if (moveOpenTasksTo != null) {
          final SprintRow target = await _sprint(moveOpenTasksTo);
          if (target.projectId != sprint.projectId ||
              target.state != SprintState.planned) {
            throw const InvalidInputException('Choose a planned sprint');
          }
        }
        final List<TaskRow> open =
            await (select(tasks)..where(
                  (t) =>
                      t.sprintId.equals(id) &
                      t.resolvedAt.isNull() &
                      t.type.equalsValue(TaskType.subtask).not(),
                ))
                .get();
        await attachedDatabase.tasksDao.assignSprint(open, moveOpenTasksTo);
        await _write(
          id,
          SprintsCompanion(
            state: const Value(SprintState.completed),
            completedAt: Value(nowTimestamp()),
          ),
        );
      });

  /// Deletes a planned sprint; its tasks return to the backlog.
  Future<void> remove(int id) => transaction(() async {
    final SprintRow sprint = await _sprint(id);
    if (sprint.state != SprintState.planned) {
      throw const SprintStateException('Only planned sprints can be deleted');
    }
    final List<TaskRow> inside =
        await (select(tasks)..where(
              (t) =>
                  t.sprintId.equals(id) &
                  t.type.equalsValue(TaskType.subtask).not(),
            ))
            .get();
    await attachedDatabase.tasksDao.assignSprint(inside, null);
    await (delete(sprints)..where((s) => s.id.equals(id))).go();
  });

  Future<void> _write(int id, SprintsCompanion values) =>
      (update(sprints)..where((s) => s.id.equals(id))).write(values);

  Future<SprintRow> _sprint(int id) async =>
      await (select(
        sprints,
      )..where((s) => s.id.equals(id))).getSingleOrNull() ??
      (throw NotFoundException('Sprint', id));
}
