part of 'settings_bloc.dart';

final class SettingsState extends Equatable {
  const SettingsState({this.settings, this.failed = false});

  /// Null until loaded.
  final Settings? settings;

  /// Whether the last load or change failed; older settings are kept.
  final bool failed;

  /// Whether the app knows enough to show its first page.
  bool get ready => settings != null || failed;

  /// Whether the first steps are still to be shown.
  bool get isNew => !(settings?.onboarded ?? true);

  ThemePreference get theme =>
      settings?.themePreference ?? ThemePreference.system;

  /// Secret agents connect with; null while they may not.
  String? get agentToken =>
      settings?.agentAccess ?? false ? settings?.agentToken : null;

  @override
  List<Object?> get props => [settings, failed];
}
