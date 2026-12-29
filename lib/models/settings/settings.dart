import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:task_manager/models/enums/enums.dart';

part 'settings.freezed.dart';
part 'settings.g.dart';

/// App preferences (single row, id 1).
@freezed
abstract class Settings with _$Settings {
  const factory Settings({
    @Default(1) int id,
    @Default(ThemePreference.system) ThemePreference themePreference,
    int? lastProjectId,

    /// Whether agents on this computer may connect.
    @Default(false) bool agentAccess,

    /// Secret an agent must send; made when access is first turned on.
    String? agentToken,

    /// Whether the first steps were finished or skipped.
    @Default(false) bool onboarded,
  }) = _Settings;

  factory Settings.fromJson(Map<String, dynamic> json) =>
      _$SettingsFromJson(json);
}
