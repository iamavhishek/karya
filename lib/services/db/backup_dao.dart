import 'package:drift/drift.dart';

import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';
import 'package:task_manager/services/db/tables.dart';

part 'backup_dao.g.dart';

/// Reads and replaces all user data as JSON maps. Preferences are not part
/// of a backup.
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
    AppSettings,
  ],
)
class BackupDao extends DatabaseAccessor<AppDatabase> with _$BackupDaoMixin {
  BackupDao(super.attachedDatabase);

  /// Parents before children, so rows can be inserted in this order.
  late final Map<
    TableInfo<Table, DataClass>,
    Insertable<Object?> Function(Map<String, dynamic>)
  >
  _tables = {
    projects: (j) => ProjectRow.fromJson(j).toCompanion(false),
    boardColumns: (j) => BoardColumnRow.fromJson(j).toCompanion(false),
    members: (j) => MemberRow.fromJson(j).toCompanion(false),
    projectMembers: (j) => ProjectMemberRow.fromJson(j).toCompanion(false),
    sprints: (j) => SprintRow.fromJson(j).toCompanion(false),
    tasks: (j) => TaskRow.fromJson(j).toCompanion(false),
    labels: (j) => LabelRow.fromJson(j).toCompanion(false),
    taskLabels: (j) => TaskLabelRow.fromJson(j).toCompanion(false),
    comments: (j) => TaskCommentRow.fromJson(j).toCompanion(false),
    taskLinks: (j) => TaskLinkRow.fromJson(j).toCompanion(false),
    activityEntries: (j) => ActivityEntryRow.fromJson(j).toCompanion(false),
    checklistItems: (j) => ChecklistItemRow.fromJson(j).toCompanion(false),
  };

  /// Tables that older backups do not have.
  static const Set<String> _newTables = {'checklist_items', 'project_members'};

  /// Values that older backups do not have.
  static const Map<String, Map<String, dynamic>> _newValues = {
    'members': {'email': '', 'jobTitle': '', 'active': true},
    'labels': {'description': ''},
  };

  /// Every table's rows, by table name, from one consistent snapshot, and
  /// who made it.
  Future<Map<String, Object?>> dump() => transaction(
    () async => {
      'me': attachedDatabase.meId,
      for (final table in _tables.keys)
        table.actualTableName: [
          for (final row in await select(table).get()) row.toJson(),
        ],
    },
  );

  /// Replaces all data with [data]. On any error nothing changes.
  Future<void> restore(Map<String, dynamic> data) async {
    final Map<TableInfo<Table, DataClass>, List<Insertable<Object?>>> parsed;
    try {
      parsed = {
        for (final MapEntry(key: table, value: parse) in _tables.entries)
          table: [
            for (final row
                in data[table.actualTableName] as List<dynamic>? ??
                    (_newTables.contains(table.actualTableName)
                        ? const <dynamic>[]
                        : throw const FormatException()))
              parse({
                ...?_newValues[table.actualTableName],
                ...row as Map<String, dynamic>,
              }),
          ],
      };
    } catch (_) {
      throw const InvalidInputException('The backup file is damaged');
    }
    try {
      await transaction(() async {
        // A task can be listed before its parent.
        await customStatement('PRAGMA defer_foreign_keys = ON');
        await update(appSettings)
            .write(const AppSettingsCompanion(lastProjectId: Value(null)));
        for (final TableInfo<Table, DataClass> table
            in _tables.keys.toList().reversed) {
          await delete(table).go();
        }
        for (final MapEntry(key: table, value: rows) in parsed.entries) {
          await batch((b) => b.insertAll(table, rows));
        }
        if (!data.containsKey('project_members')) {
          await attachedDatabase.grantAccessToAll();
        }
        await update(appSettings).write(
          AppSettingsCompanion(currentMemberId: Value(data['me'] as int?)),
        );
        await _checkConsistency();
      });
      await attachedDatabase.loadMe();
      attachedDatabase.historyDao.forget();
    } on DbException {
      rethrow;
    } catch (_) {
      throw const InvalidInputException('The backup file is damaged');
    }
  }

  /// Rules the app relies on that foreign keys don't cover.
  Future<void> _checkConsistency() async {
    final List<QueryRow> broken = await customSelect(
      'SELECT 1 FROM tasks t LEFT JOIN board_columns c ON c.id = t.column_id '
      'WHERE c.id IS NULL OR c.project_id <> t.project_id '
      'UNION ALL SELECT 1 FROM projects p WHERE '
      "NOT EXISTS (SELECT 1 FROM board_columns c WHERE c.project_id = p.id AND c.category = 'todo') "
      "OR NOT EXISTS (SELECT 1 FROM board_columns c WHERE c.project_id = p.id AND c.category = 'done') "
      'OR p.next_task_number <= (SELECT COALESCE(MAX(number), 0) FROM tasks t WHERE t.project_id = p.id) '
      'UNION ALL SELECT 1 FROM pragma_foreign_key_check LIMIT 1',
    ).get();
    if (broken.isNotEmpty) {
      throw const InvalidInputException('The backup file is damaged');
    }
  }
}
