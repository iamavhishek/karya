// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Settings {

 int get id; ThemePreference get themePreference; int? get lastProjectId;/// Whether agents on this computer may connect.
 bool get agentAccess;/// Secret an agent must send; made when access is first turned on.
 String? get agentToken;/// Whether the first steps were finished or skipped.
 bool get onboarded;
/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsCopyWith<Settings> get copyWith => _$SettingsCopyWithImpl<Settings>(this as Settings, _$identity);

  /// Serializes this Settings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Settings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Settings&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.themePreference, _this.themePreference) || other.themePreference == _this.themePreference)&&(identical(other.lastProjectId, _this.lastProjectId) || other.lastProjectId == _this.lastProjectId)&&(identical(other.agentAccess, _this.agentAccess) || other.agentAccess == _this.agentAccess)&&(identical(other.agentToken, _this.agentToken) || other.agentToken == _this.agentToken)&&(identical(other.onboarded, _this.onboarded) || other.onboarded == _this.onboarded));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Settings;
  return Object.hash(runtimeType,_this.id,_this.themePreference,_this.lastProjectId,_this.agentAccess,_this.agentToken,_this.onboarded);
}

@override
String toString() {
  final _this = this as Settings;
  return 'Settings(id: ${_this.id}, themePreference: ${_this.themePreference}, lastProjectId: ${_this.lastProjectId}, agentAccess: ${_this.agentAccess}, agentToken: ${_this.agentToken}, onboarded: ${_this.onboarded})';
}


}

/// @nodoc
abstract mixin class $SettingsCopyWith<$Res>  {
  factory $SettingsCopyWith(Settings value, $Res Function(Settings) _then) = _$SettingsCopyWithImpl;
@useResult
$Res call({
 int id, ThemePreference themePreference, int? lastProjectId, bool agentAccess, String? agentToken, bool onboarded
});




}
/// @nodoc
class _$SettingsCopyWithImpl<$Res>
    implements $SettingsCopyWith<$Res> {
  _$SettingsCopyWithImpl(this._self, this._then);

  final Settings _self;
  final $Res Function(Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? themePreference = null,Object? lastProjectId = freezed,Object? agentAccess = null,Object? agentToken = freezed,Object? onboarded = null,}) {
  return _then(Settings(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,themePreference: null == themePreference ? _self.themePreference : themePreference // ignore: cast_nullable_to_non_nullable
as ThemePreference,lastProjectId: freezed == lastProjectId ? _self.lastProjectId : lastProjectId // ignore: cast_nullable_to_non_nullable
as int?,agentAccess: null == agentAccess ? _self.agentAccess : agentAccess // ignore: cast_nullable_to_non_nullable
as bool,agentToken: freezed == agentToken ? _self.agentToken : agentToken // ignore: cast_nullable_to_non_nullable
as String?,onboarded: null == onboarded ? _self.onboarded : onboarded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Settings].
extension SettingsPatterns on Settings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Settings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Settings value)  $default,){
final _that = this;
switch (_that) {
case _Settings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Settings value)?  $default,){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  ThemePreference themePreference,  int? lastProjectId,  bool agentAccess,  String? agentToken,  bool onboarded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.id,_that.themePreference,_that.lastProjectId,_that.agentAccess,_that.agentToken,_that.onboarded);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  ThemePreference themePreference,  int? lastProjectId,  bool agentAccess,  String? agentToken,  bool onboarded)  $default,) {final _that = this;
switch (_that) {
case _Settings():
return $default(_that.id,_that.themePreference,_that.lastProjectId,_that.agentAccess,_that.agentToken,_that.onboarded);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  ThemePreference themePreference,  int? lastProjectId,  bool agentAccess,  String? agentToken,  bool onboarded)?  $default,) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.id,_that.themePreference,_that.lastProjectId,_that.agentAccess,_that.agentToken,_that.onboarded);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Settings implements Settings {
  const _Settings({this.id = 1, this.themePreference = ThemePreference.system, this.lastProjectId, this.agentAccess = false, this.agentToken, this.onboarded = false});
  factory _Settings.fromJson(Map<String, dynamic> json) => _$SettingsFromJson(json);

@override@JsonKey() final  int id;
@override@JsonKey() final  ThemePreference themePreference;
@override final  int? lastProjectId;
/// Whether agents on this computer may connect.
@override@JsonKey() final  bool agentAccess;
/// Secret an agent must send; made when access is first turned on.
@override final  String? agentToken;
/// Whether the first steps were finished or skipped.
@override@JsonKey() final  bool onboarded;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsCopyWith<_Settings> get copyWith => __$SettingsCopyWithImpl<_Settings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings&&(identical(other.id, id) || other.id == id)&&(identical(other.themePreference, themePreference) || other.themePreference == themePreference)&&(identical(other.lastProjectId, lastProjectId) || other.lastProjectId == lastProjectId)&&(identical(other.agentAccess, agentAccess) || other.agentAccess == agentAccess)&&(identical(other.agentToken, agentToken) || other.agentToken == agentToken)&&(identical(other.onboarded, onboarded) || other.onboarded == onboarded));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,themePreference,lastProjectId,agentAccess,agentToken,onboarded);
}

@override
String toString() {
    return 'Settings(id: $id, themePreference: $themePreference, lastProjectId: $lastProjectId, agentAccess: $agentAccess, agentToken: $agentToken, onboarded: $onboarded)';
}


}

/// @nodoc
abstract mixin class _$SettingsCopyWith<$Res> implements $SettingsCopyWith<$Res> {
  factory _$SettingsCopyWith(_Settings value, $Res Function(_Settings) _then) = __$SettingsCopyWithImpl;
@override @useResult
$Res call({
 int id, ThemePreference themePreference, int? lastProjectId, bool agentAccess, String? agentToken, bool onboarded
});




}
/// @nodoc
class __$SettingsCopyWithImpl<$Res>
    implements _$SettingsCopyWith<$Res> {
  __$SettingsCopyWithImpl(this._self, this._then);

  final _Settings _self;
  final $Res Function(_Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? themePreference = null,Object? lastProjectId = freezed,Object? agentAccess = null,Object? agentToken = freezed,Object? onboarded = null,}) {
  return _then(_Settings(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,themePreference: null == themePreference ? _self.themePreference : themePreference // ignore: cast_nullable_to_non_nullable
as ThemePreference,lastProjectId: freezed == lastProjectId ? _self.lastProjectId : lastProjectId // ignore: cast_nullable_to_non_nullable
as int?,agentAccess: null == agentAccess ? _self.agentAccess : agentAccess // ignore: cast_nullable_to_non_nullable
as bool,agentToken: freezed == agentToken ? _self.agentToken : agentToken // ignore: cast_nullable_to_non_nullable
as String?,onboarded: null == onboarded ? _self.onboarded : onboarded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
