import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/settings/settings.dart';
import 'package:task_manager/repositories/settings/settings_repo.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/settings_dao.dart';

/// [SettingsRepo] backed by the local drift database.
class SettingsRepoImpl implements SettingsRepo {
  SettingsRepoImpl(AppDatabase db) : _dao = db.settingsDao;

  final SettingsDao _dao;

  @override
  Future<Settings> get() => _dao.get();

  @override
  Future<void> setTheme(ThemePreference theme) => _dao.setTheme(theme);

  @override
  Future<void> setAgentAccess({required bool enabled, required String token}) =>
      _dao.setAgentAccess(enabled: enabled, token: token);

  @override
  Future<void> setOnboarded() => _dao.setOnboarded();

  @override
  Future<void> setLastProject(int? projectId) => _dao.setLastProject(projectId);
}
