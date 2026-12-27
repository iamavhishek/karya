part of 'settings_bloc.dart';

final class SettingsState extends Equatable {
  const SettingsState({this.settings});

  /// Null until loaded.
  final Settings? settings;

  ThemePreference get theme =>
      settings?.themePreference ?? ThemePreference.system;

  /// Secret agents connect with; null while they may not.
  String? get agentToken =>
      settings?.agentAccess ?? false ? settings?.agentToken : null;

  @override
  List<Object?> get props => [settings];
}
