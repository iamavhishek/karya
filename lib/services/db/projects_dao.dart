import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';
import 'package:task_manager/services/db/db_support.dart';
import 'package:task_manager/services/db/tables.dart';

part 'projects_dao.g.dart';

/// Projects with their board columns and labels.
@DriftAccessor(
  tables: [
    Projects,
    ProjectMembers,
    BoardColumns,
    Labels,
    TaskLabels,
    Tasks,
    ActivityEntries,
  ],
)
class ProjectsDao extends DatabaseAccessor<AppDatabase>
    with _$ProjectsDaoMixin {
  ProjectsDao(super.attachedDatabase);

  static final RegExp _keyPattern = RegExp(r'^[A-Z][A-Z0-9]{1,9}$');

  static const List<(String, ColumnCategory)> _defaultColumns = [
    ('To Do', ColumnCategory.todo),
    ('In Progress', ColumnCategory.inProgress),
    ('In Review', ColumnCategory.inProgress),
    ('Done', ColumnCategory.done),
  ];

  /// All projects by name, archived ones included. "Project 2" comes before
  /// "Project 10".
  Future<List<Project>> getProjects() async {
    final List<Project> found = await select(projects)
        .map(projectFromRow)
        .get();
    return found..sort((a, b) {
      final int order = compareAsciiLowerCaseNatural(a.name, b.name);
      return order != 0 ? order : a.id.compareTo(b.id);
    });
  }

  /// Active projects worked on last, newest first. A new project counts from
  /// when it was made.
  Future<List<int>> getRecentIds({int limit = 6}) async {
    final Expression<DateTime> changed = coalesce([
      tasks.updatedAt.max(),
      projects.createdAt,
    ]);
    return (selectOnly(projects).join([
            leftOuterJoin(
              tasks,
              tasks.projectId.equalsExp(projects.id),
              useColumns: false,
            ),
          ])
          ..addColumns([projects.id])
          ..where(projects.archived.equals(false))
          ..groupBy([projects.id])
          ..orderBy([
            OrderingTerm.desc(changed),
            OrderingTerm.desc(projects.id),
          ])
          ..limit(limit))
        .map((r) => r.read(projects.id)!)
        .get();
  }

  Future<List<BoardColumn>> getColumns(int projectId) =>
      _columnsOf(projectId).map(columnFromRow).get();

  Future<List<Label>> getLabels(int projectId) =>
      (select(labels)
            ..where((l) => l.projectId.equals(projectId))
            ..orderBy([(l) => OrderingTerm.asc(l.name)]))
          .map(labelFromRow)
          .get();

  /// Creates a project with its default columns and returns its id. Whoever
  /// creates it is its admin.
  Future<int> add({
    required String name,
    required String key,
    String description = '',
    int color = 0,
  }) => transaction(() async {
    final String cleanName = requireText(
      name,
      label: 'Project name',
      maxLength: 60,
    );
    final int id = await into(projects).insert(
      ProjectsCompanion.insert(
        name: cleanName,
        key: await _checkKey(key),
        description: Value(description.trim()),
        color: Value(color),
      ),
    );
    for (final (i, (name, category)) in _defaultColumns.indexed) {
      await into(boardColumns).insert(
        BoardColumnsCompanion.insert(
          projectId: id,
          name: name,
          category: category,
          sortOrder: i,
        ),
      );
    }
    if (attachedDatabase.meId case final int me) {
      await into(projectMembers).insert(
        ProjectMembersCompanion.insert(
          projectId: id,
          memberId: me,
          role: const Value(MemberRole.admin),
        ),
      );
    }
    return id;
  });

  /// Fields left null keep their value.
  Future<void> edit(
    int id, {
    String? name,
    String? key,
    String? description,
    int? color,
  }) => transaction(() async {
    await _project(id);
    await (update(projects)..where((p) => p.id.equals(id))).write(
      ProjectsCompanion(
        name: Value.absentIfNull(
          name == null
              ? null
              : requireText(name, label: 'Project name', maxLength: 60),
        ),
        key: Value.absentIfNull(
          key == null ? null : await _checkKey(key, exceptId: id),
        ),
        description: Value.absentIfNull(description?.trim()),
        color: Value.absentIfNull(color),
      ),
    );
  });

  Future<void> setArchived(int id, bool archived) async {
    await _project(id);
    await (update(projects)..where((p) => p.id.equals(id))).write(
      ProjectsCompanion(archived: Value(archived)),
    );
  }

  /// Deletes the project and everything in it.
  Future<void> remove(int id) => transaction(() async {
    await _project(id);
    // Tasks first: their column reference would block the cascade.
    await (delete(tasks)..where((t) => t.projectId.equals(id))).go();
    await (delete(projects)..where((p) => p.id.equals(id))).go();
  });

  Future<int> addColumn(
    int projectId, {
    required String name,
    required ColumnCategory category,
  }) => transaction(() async {
    await _project(projectId);
    final List<BoardColumnRow> existing = await _columnsOf(projectId).get();
    return into(boardColumns).insert(
      BoardColumnsCompanion.insert(
        projectId: projectId,
        name: requireText(name, label: 'Column name', maxLength: 30),
        category: category,
        sortOrder: existing.isEmpty ? 0 : existing.last.sortOrder + 1,
      ),
    );
  });

  Future<void> editColumn(int id, {String? name, ColumnCategory? category}) =>
      transaction(() async {
        final BoardColumnRow column = await _column(id);
        final ColumnCategory newCategory = category ?? column.category;
        if (newCategory != column.category) {
          await _requireOtherOfCategory(column);
        }
        await (update(boardColumns)..where((c) => c.id.equals(id))).write(
          BoardColumnsCompanion(
            name: Value.absentIfNull(
              name == null
                  ? null
                  : requireText(name, label: 'Column name', maxLength: 30),
            ),
            category: Value(newCategory),
          ),
        );
        await _syncResolved(id, newCategory);
      });

  /// New order, left to right. [orderedIds] must be all of the project's
  /// columns.
  Future<void> reorderColumns(int projectId, List<int> orderedIds) =>
      transaction(() async {
        final Iterable<int> ids = (await _columnsOf(
          projectId,
        ).get()).map((c) => c.id);
        if (ids.length != orderedIds.length ||
            !ids.toSet().containsAll(orderedIds)) {
          throw const InvalidInputException('The columns have changed');
        }
        for (final (i, id) in orderedIds.indexed) {
          await (update(boardColumns)..where((c) => c.id.equals(id))).write(
            BoardColumnsCompanion(sortOrder: Value(i)),
          );
        }
      });

  /// Deletes a column. Its tasks go to [moveTasksTo]; without a target the
  /// column must be empty.
  Future<void> removeColumn(int id, {int? moveTasksTo}) =>
      transaction(() async {
        final BoardColumnRow column = await _column(id);
        await _requireOtherOfCategory(column);
        final List<TaskRow> affected = await (select(
          tasks,
        )..where((t) => t.columnId.equals(id))).get();
        if (affected.isNotEmpty) {
          if (moveTasksTo == null) throw ColumnNotEmptyException(id);
          final BoardColumnRow target = await _column(moveTasksTo);
          if (target.projectId != column.projectId || target.id == id) {
            throw const InvalidInputException('Choose another column');
          }
          final DateTime at = nowTimestamp();
          await (update(tasks)..where((t) => t.columnId.equals(id))).write(
            TasksCompanion(columnId: Value(target.id), updatedAt: Value(at)),
          );
          for (final task in affected) {
            await logActivity(
              attachedDatabase,
              taskId: task.id,
              field: ActivityField.status,
              oldValue: column.name,
              newValue: target.name,
              createdAt: at,
            );
          }
          await _syncResolved(target.id, target.category);
        }
        await (delete(boardColumns)..where((c) => c.id.equals(id))).go();
      });

  Future<int> addLabel(
    int projectId, {
    required String name,
    int color = 0,
    String description = '',
  }) => transaction(() async {
    await _project(projectId);
    final String clean = requireText(name, label: 'Label name', maxLength: 30);
    await _uniqueLabel(projectId, clean);
    return into(labels).insert(
      LabelsCompanion.insert(
        projectId: projectId,
        name: clean,
        color: Value(color),
        description: Value(_labelNote(description)),
      ),
    );
  });

  static String _labelNote(String text) {
    if (text.trim().length > 200) {
      throw const InvalidInputException('Label description is too long');
    }
    return text.trim();
  }

  Future<LabelRow> _label(int id) async =>
      await (select(labels)..where((l) => l.id.equals(id))).getSingleOrNull() ??
      (throw NotFoundException('Label', id));

  /// Puts the label [intoId] on every task that has [id], then deletes [id].
  Future<void> mergeLabel(int id, {required int intoId}) =>
      transaction(() async {
        final LabelRow from = await _label(id);
        final LabelRow target = await _label(intoId);
        if (id == intoId || from.projectId != target.projectId) {
          throw const InvalidInputException('Choose another label');
        }
        final DateTime at = nowTimestamp();
        final Map<int, Set<String>> before = {};
        final List<TypedResult> rows =
            await (select(taskLabels).join([
                  innerJoin(labels, labels.id.equalsExp(taskLabels.labelId)),
                ])..where(
                  taskLabels.taskId.isInQuery(
                    selectOnly(taskLabels)
                      ..addColumns([taskLabels.taskId])
                      ..where(taskLabels.labelId.equals(id)),
                  ),
                ))
                .get();
        for (final r in rows) {
          before
              .putIfAbsent(r.readTable(taskLabels).taskId, () => {})
              .add(r.readTable(labels).name);
        }
        for (final MapEntry(key: taskId, value: names) in before.entries) {
          await into(taskLabels).insert(
            TaskLabelsCompanion.insert(taskId: taskId, labelId: intoId),
            mode: InsertMode.insertOrIgnore,
          );
          await logActivity(
            attachedDatabase,
            taskId: taskId,
            field: ActivityField.labels,
            oldValue: displayLabels(names),
            newValue: displayLabels({...names, target.name}..remove(from.name)),
            createdAt: at,
          );
        }
        await removeLabel(id);
      });

  Future<void> editLabel(
    int id, {
    String? name,
    int? color,
    String? description,
  }) => transaction(() async {
    final LabelRow label = await _label(id);
    final String? clean = name == null
        ? null
        : requireText(name, label: 'Label name', maxLength: 30);
    if (clean != null) {
      await _uniqueLabel(label.projectId, clean, exceptId: id);
    }
    await (update(labels)..where((l) => l.id.equals(id))).write(
      LabelsCompanion(
        name: Value.absentIfNull(clean),
        color: Value.absentIfNull(color),
        description: Value.absentIfNull(
          description == null ? null : _labelNote(description),
        ),
      ),
    );
  });

  Future<void> removeLabel(int id) => transaction(() async {
    // Explicit, so task streams see the change to task_labels.
    await (delete(taskLabels)..where((l) => l.labelId.equals(id))).go();
    await (delete(labels)..where((l) => l.id.equals(id))).go();
  });

  SimpleSelectStatement<$BoardColumnsTable, BoardColumnRow> _columnsOf(
    int projectId,
  ) => select(boardColumns)
    ..where((c) => c.projectId.equals(projectId))
    ..orderBy([
      (c) => OrderingTerm.asc(c.sortOrder),
      (c) => OrderingTerm.asc(c.id),
    ]);

  Future<ProjectRow> _project(int id) async =>
      await (select(
        projects,
      )..where((p) => p.id.equals(id))).getSingleOrNull() ??
      (throw NotFoundException('Project', id));

  Future<BoardColumnRow> _column(int id) async =>
      await (select(
        boardColumns,
      )..where((c) => c.id.equals(id))).getSingleOrNull() ??
      (throw NotFoundException('Column', id));

  Future<String> _checkKey(String key, {int? exceptId}) async {
    final String clean = key.trim().toUpperCase();
    if (!_keyPattern.hasMatch(clean)) {
      throw const InvalidInputException(
        'The key needs 2-10 letters or digits and must start with a letter',
      );
    }
    final ProjectRow? clash = await (select(
      projects,
    )..where((p) => p.key.equals(clean))).getSingleOrNull();
    if (clash != null && clash.id != exceptId) {
      throw DuplicateNameException(clean);
    }
    return clean;
  }

  Future<void> _uniqueLabel(int projectId, String name, {int? exceptId}) async {
    final LabelRow? clash =
        await (select(labels)..where(
              (l) => l.projectId.equals(projectId) & l.name.equals(name),
            ))
            .getSingleOrNull();
    if (clash != null && clash.id != exceptId) {
      throw DuplicateNameException(name);
    }
  }

  /// A project always keeps a to-do and a done column.
  Future<void> _requireOtherOfCategory(BoardColumnRow column) async {
    if (column.category == ColumnCategory.inProgress) return;
    final List<BoardColumnRow> all = await _columnsOf(column.projectId).get();
    if (!all.any((c) => c.id != column.id && c.category == column.category)) {
      throw InvalidInputException(
        'A project needs at least one "${column.category.displayName}" column',
      );
    }
  }

  /// Makes `resolvedAt` of a column's tasks agree with its [category].
  Future<void> _syncResolved(int columnId, ColumnCategory category) async {
    final done = category == ColumnCategory.done;
    await (update(tasks)..where(
          (t) =>
              t.columnId.equals(columnId) &
              (done ? t.resolvedAt.isNull() : t.resolvedAt.isNotNull()),
        ))
        .write(TasksCompanion(resolvedAt: Value(done ? nowTimestamp() : null)));
  }
}
