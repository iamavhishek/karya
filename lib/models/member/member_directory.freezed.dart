// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_directory.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MemberDirectory {

/// By name, people who left included.
 List<Member> get members; List<ProjectAccess> get access;/// The person who uses the app; null until they said who they are.
 int? get meId;/// Unfinished tasks per project and person.
 Map<(int, int,), int> get openTasks;
/// Create a copy of MemberDirectory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberDirectoryCopyWith<MemberDirectory> get copyWith => _$MemberDirectoryCopyWithImpl<MemberDirectory>(this as MemberDirectory, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MemberDirectory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberDirectory&&const DeepCollectionEquality().equals(other.members, _this.members)&&const DeepCollectionEquality().equals(other.access, _this.access)&&(identical(other.meId, _this.meId) || other.meId == _this.meId)&&const DeepCollectionEquality().equals(other.openTasks, _this.openTasks));
}


@override
int get hashCode {
  final _this = this as MemberDirectory;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.members),const DeepCollectionEquality().hash(_this.access),_this.meId,const DeepCollectionEquality().hash(_this.openTasks));
}

@override
String toString() {
  final _this = this as MemberDirectory;
  return 'MemberDirectory(members: ${_this.members}, access: ${_this.access}, meId: ${_this.meId}, openTasks: ${_this.openTasks})';
}


}

/// @nodoc
abstract mixin class $MemberDirectoryCopyWith<$Res>  {
  factory $MemberDirectoryCopyWith(MemberDirectory value, $Res Function(MemberDirectory) _then) = _$MemberDirectoryCopyWithImpl;
@useResult
$Res call({
 List<Member> members, List<ProjectAccess> access, int? meId, Map<(int, int,), int> openTasks
});




}
/// @nodoc
class _$MemberDirectoryCopyWithImpl<$Res>
    implements $MemberDirectoryCopyWith<$Res> {
  _$MemberDirectoryCopyWithImpl(this._self, this._then);

  final MemberDirectory _self;
  final $Res Function(MemberDirectory) _then;

/// Create a copy of MemberDirectory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? members = null,Object? access = null,Object? meId = freezed,Object? openTasks = null,}) {
  return _then(MemberDirectory(
members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<Member>,access: null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as List<ProjectAccess>,meId: freezed == meId ? _self.meId : meId // ignore: cast_nullable_to_non_nullable
as int?,openTasks: null == openTasks ? _self.openTasks : openTasks // ignore: cast_nullable_to_non_nullable
as Map<(int, int,), int>,
  ));
}

}


/// Adds pattern-matching-related methods to [MemberDirectory].
extension MemberDirectoryPatterns on MemberDirectory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemberDirectory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemberDirectory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemberDirectory value)  $default,){
final _that = this;
switch (_that) {
case _MemberDirectory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemberDirectory value)?  $default,){
final _that = this;
switch (_that) {
case _MemberDirectory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Member> members,  List<ProjectAccess> access,  int? meId,  Map<(int, int,), int> openTasks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemberDirectory() when $default != null:
return $default(_that.members,_that.access,_that.meId,_that.openTasks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Member> members,  List<ProjectAccess> access,  int? meId,  Map<(int, int,), int> openTasks)  $default,) {final _that = this;
switch (_that) {
case _MemberDirectory():
return $default(_that.members,_that.access,_that.meId,_that.openTasks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Member> members,  List<ProjectAccess> access,  int? meId,  Map<(int, int,), int> openTasks)?  $default,) {final _that = this;
switch (_that) {
case _MemberDirectory() when $default != null:
return $default(_that.members,_that.access,_that.meId,_that.openTasks);case _:
  return null;

}
}

}

/// @nodoc


class _MemberDirectory extends MemberDirectory {
  const _MemberDirectory({ List<Member> members = const <Member>[],  List<ProjectAccess> access = const <ProjectAccess>[], this.meId,  Map<(int, int,), int> openTasks = const <(int, int), int>{}}): _members = members,_access = access,_openTasks = openTasks,super._();
  

/// By name, people who left included.
 final  List<Member> _members;
/// By name, people who left included.
@override@JsonKey() List<Member> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

 final  List<ProjectAccess> _access;
@override@JsonKey() List<ProjectAccess> get access {
  if (_access is EqualUnmodifiableListView) return _access;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_access);
}

/// The person who uses the app; null until they said who they are.
@override final  int? meId;
/// Unfinished tasks per project and person.
 final  Map<(int, int,), int> _openTasks;
/// Unfinished tasks per project and person.
@override@JsonKey() Map<(int, int,), int> get openTasks {
  if (_openTasks is EqualUnmodifiableMapView) return _openTasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_openTasks);
}


/// Create a copy of MemberDirectory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberDirectoryCopyWith<_MemberDirectory> get copyWith => __$MemberDirectoryCopyWithImpl<_MemberDirectory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemberDirectory&&const DeepCollectionEquality().equals(other.members, _members)&&const DeepCollectionEquality().equals(other.access, _access)&&(identical(other.meId, meId) || other.meId == meId)&&const DeepCollectionEquality().equals(other.openTasks, _openTasks));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_members),const DeepCollectionEquality().hash(_access),meId,const DeepCollectionEquality().hash(_openTasks));
}

@override
String toString() {
    return 'MemberDirectory(members: $members, access: $access, meId: $meId, openTasks: $openTasks)';
}


}

/// @nodoc
abstract mixin class _$MemberDirectoryCopyWith<$Res> implements $MemberDirectoryCopyWith<$Res> {
  factory _$MemberDirectoryCopyWith(_MemberDirectory value, $Res Function(_MemberDirectory) _then) = __$MemberDirectoryCopyWithImpl;
@override @useResult
$Res call({
 List<Member> members, List<ProjectAccess> access, int? meId, Map<(int, int,), int> openTasks
});




}
/// @nodoc
class __$MemberDirectoryCopyWithImpl<$Res>
    implements _$MemberDirectoryCopyWith<$Res> {
  __$MemberDirectoryCopyWithImpl(this._self, this._then);

  final _MemberDirectory _self;
  final $Res Function(_MemberDirectory) _then;

/// Create a copy of MemberDirectory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? members = null,Object? access = null,Object? meId = freezed,Object? openTasks = null,}) {
  return _then(_MemberDirectory(
members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<Member>,access: null == access ? _self._access : access // ignore: cast_nullable_to_non_nullable
as List<ProjectAccess>,meId: freezed == meId ? _self.meId : meId // ignore: cast_nullable_to_non_nullable
as int?,openTasks: null == openTasks ? _self._openTasks : openTasks // ignore: cast_nullable_to_non_nullable
as Map<(int, int,), int>,
  ));
}


}

// dart format on
