import 'package:drift/drift.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/settings/settings.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';
import 'package:task_manager/services/db/db_support.dart';
import 'package:task_manager/services/db/tables.dart';

part 'settings_dao.g.dart';

/// The single app settings row (id 1), created with the database.
@DriftAccessor(tables: <Type>[AppSettings, Projects])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.attachedDatabase);

  SimpleSelectStatement<$AppSettingsTable, SettingsRow> get _row =>
      select(appSettings)..where(($AppSettingsTable s) => s.id.equals(1));

  /// Reads the settings row.
  Future<Settings> get() async => settingsFromRow(await _row.getSingle());

  /// Saves the theme preference.
  Future<void> setTheme(ThemePreference theme) =>
      (update(
        appSettings,
      )..where(($AppSettingsTable s) => s.id.equals(1))).write(
        AppSettingsCompanion(themePreference: Value<ThemePreference>(theme)),
      );

  /// Lets agents connect with [token], or no longer.
  Future<void> setAgentAccess({required bool enabled, required String token}) =>
      update(appSettings).write(
        AppSettingsCompanion(
          agentAccess: Value(enabled),
          agentToken: Value(token),
        ),
      );

  /// Remembers that the first steps are done.
  Future<void> setOnboarded() =>
      update(appSettings)
          .write(const AppSettingsCompanion(onboarded: Value(true)));

  /// Saves the last opened project; null clears it.
  Future<void> setLastProject(int? projectId) => transaction(() async {
    if (projectId != null) {
      final ProjectRow? project = await (select(
        projects,
      )..where(($ProjectsTable p) => p.id.equals(projectId))).getSingleOrNull();
      if (project == null) throw NotFoundException('Project', projectId);
    }
    await (update(appSettings)..where(($AppSettingsTable s) => s.id.equals(1)))
        .write(AppSettingsCompanion(lastProjectId: Value<int?>(projectId)));
  });
}
