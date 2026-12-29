part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the settings, at the start and after a change made elsewhere.
final class SettingsRefreshed extends SettingsEvent {
  const SettingsRefreshed();
}

/// Remembers the project that was opened last.
final class SettingsLastProjectChanged extends SettingsEvent {
  const SettingsLastProjectChanged(this.projectId);
  final int projectId;

  @override
  List<Object?> get props => [projectId];
}

/// The first steps were finished or skipped.
final class SettingsOnboarded extends SettingsEvent {
  const SettingsOnboarded();
}

final class SettingsThemeChanged extends SettingsEvent {
  const SettingsThemeChanged(this.theme);
  final ThemePreference theme;

  @override
  List<Object?> get props => [theme];
}

/// Lets agents connect or not. [renew] makes the old secret useless.
final class SettingsAgentAccessChanged extends SettingsEvent {
  const SettingsAgentAccessChanged({required this.enabled, this.renew = false});
  final bool enabled;
  final bool renew;

  @override
  List<Object?> get props => [enabled, renew];
}
