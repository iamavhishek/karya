import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/services/db/backup_dao.dart';
import 'package:task_manager/services/db/history_dao.dart';
import 'package:task_manager/services/db/members_dao.dart';
import 'package:task_manager/services/db/projects_dao.dart';
import 'package:task_manager/services/db/proposals_dao.dart';
import 'package:task_manager/services/db/settings_dao.dart';
import 'package:task_manager/services/db/sprints_dao.dart';
import 'package:task_manager/services/db/tables.dart';
import 'package:task_manager/services/db/tasks_dao.dart';

part 'app_database.g.dart';

/// Local SQLite database (browser storage on web).
///
/// Pass a [QueryExecutor] in tests, e.g. `NativeDatabase.memory()`.
@DriftDatabase(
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
    Proposals,
    ProposalChanges,
    AppSettings,
  ],
  daos: [
    ProjectsDao,
    TasksDao,
    SprintsDao,
    MembersDao,
    SettingsDao,
    BackupDao,
    HistoryDao,
    ProposalsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'task_manager',
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  @override
  int get schemaVersion => 4;

  /// The person who uses the app; new tasks, comments and history are
  /// theirs. Kept here because every write needs it.
  int? meId;

  Future<void> loadMe() async =>
      meId = (await select(appSettings).getSingleOrNull())?.currentMemberId;

  /// Before there was access per project, everyone could be assigned
  /// everywhere. Keeps that true for older data.
  Future<void> grantAccessToAll() => customStatement(
    'INSERT OR IGNORE INTO project_members (project_id, member_id, role) '
    "SELECT p.id, m.id, 'member' FROM projects p, members m",
  );

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(appSettings).insert(const AppSettingsCompanion());
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(checklistItems);
        await m.createTable(proposals);
        await m.createTable(proposalChanges);
        await m.createIndex(idxChecklistTask);
        await m.createIndex(idxChangesProposal);
        await m.addColumn(activityEntries, activityEntries.actor);
        await m.addColumn(appSettings, appSettings.agentAccess);
        await m.addColumn(appSettings, appSettings.agentToken);
      }
      if (from < 3) {
        await m.createTable(projectMembers);
        await m.addColumn(members, members.email);
        await m.addColumn(members, members.jobTitle);
        await m.addColumn(members, members.active);
        await m.addColumn(labels, labels.description);
        await m.addColumn(tasks, tasks.reporterId);
        await m.addColumn(comments, comments.authorId);
        await m.addColumn(comments, comments.agent);
        await m.addColumn(activityEntries, activityEntries.memberId);
        await m.addColumn(appSettings, appSettings.currentMemberId);
        await grantAccessToAll();
      }
      if (from < 4) {
        await m.addColumn(appSettings, appSettings.onboarded);
        // Who already works with the app needs no first steps.
        await customStatement(
          'UPDATE app_settings SET onboarded = 1 WHERE '
          'EXISTS (SELECT 1 FROM projects) OR EXISTS (SELECT 1 FROM members)',
        );
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await loadMe();
    },
  );
}
