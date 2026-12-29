// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Settings _$SettingsFromJson(Map<String, dynamic> json) => _Settings(
  id: (json['id'] as num?)?.toInt() ?? 1,
  themePreference:
      $enumDecodeNullable(_$ThemePreferenceEnumMap, json['themePreference']) ??
      ThemePreference.system,
  lastProjectId: (json['lastProjectId'] as num?)?.toInt(),
  agentAccess: json['agentAccess'] as bool? ?? false,
  agentToken: json['agentToken'] as String?,
  onboarded: json['onboarded'] as bool? ?? false,
);

Map<String, dynamic> _$SettingsToJson(_Settings instance) => <String, dynamic>{
  'id': instance.id,
  'themePreference': _$ThemePreferenceEnumMap[instance.themePreference]!,
  'lastProjectId': instance.lastProjectId,
  'agentAccess': instance.agentAccess,
  'agentToken': instance.agentToken,
  'onboarded': instance.onboarded,
};

const _$ThemePreferenceEnumMap = {
  ThemePreference.system: 'system',
  ThemePreference.light: 'light',
  ThemePreference.dark: 'dark',
};
