import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/settings/settings.dart';

/// App preferences.
abstract interface class SettingsRepo {
  Future<Settings> get();
  Future<void> setTheme(ThemePreference theme);

  /// Lets agents connect with [token], or no longer.
  Future<void> setAgentAccess({required bool enabled, required String token});

  /// Remembers that the first steps are done.
  Future<void> setOnboarded();

  /// Project to reopen on the next launch.
  Future<void> setLastProject(int? projectId);
}
