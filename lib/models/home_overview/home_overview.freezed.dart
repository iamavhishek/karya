// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_overview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeOverview {

/// Open tasks that are overdue or due within a week, soonest first.
 List<Task> get due;/// Open tasks changed last, newest first.
 List<Task> get recent;/// Task counts by project id; projects without tasks are missing.
 Map<int, ProjectProgress> get progress;
/// Create a copy of HomeOverview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeOverviewCopyWith<HomeOverview> get copyWith => _$HomeOverviewCopyWithImpl<HomeOverview>(this as HomeOverview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HomeOverview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeOverview&&const DeepCollectionEquality().equals(other.due, _this.due)&&const DeepCollectionEquality().equals(other.recent, _this.recent)&&const DeepCollectionEquality().equals(other.progress, _this.progress));
}


@override
int get hashCode {
  final _this = this as HomeOverview;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.due),const DeepCollectionEquality().hash(_this.recent),const DeepCollectionEquality().hash(_this.progress));
}

@override
String toString() {
  final _this = this as HomeOverview;
  return 'HomeOverview(due: ${_this.due}, recent: ${_this.recent}, progress: ${_this.progress})';
}


}

/// @nodoc
abstract mixin class $HomeOverviewCopyWith<$Res>  {
  factory $HomeOverviewCopyWith(HomeOverview value, $Res Function(HomeOverview) _then) = _$HomeOverviewCopyWithImpl;
@useResult
$Res call({
 List<Task> due, List<Task> recent, Map<int, ProjectProgress> progress
});




}
/// @nodoc
class _$HomeOverviewCopyWithImpl<$Res>
    implements $HomeOverviewCopyWith<$Res> {
  _$HomeOverviewCopyWithImpl(this._self, this._then);

  final HomeOverview _self;
  final $Res Function(HomeOverview) _then;

/// Create a copy of HomeOverview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? due = null,Object? recent = null,Object? progress = null,}) {
  return _then(HomeOverview(
due: null == due ? _self.due : due // ignore: cast_nullable_to_non_nullable
as List<Task>,recent: null == recent ? _self.recent : recent // ignore: cast_nullable_to_non_nullable
as List<Task>,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as Map<int, ProjectProgress>,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeOverview].
extension HomeOverviewPatterns on HomeOverview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeOverview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeOverview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeOverview value)  $default,){
final _that = this;
switch (_that) {
case _HomeOverview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeOverview value)?  $default,){
final _that = this;
switch (_that) {
case _HomeOverview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Task> due,  List<Task> recent,  Map<int, ProjectProgress> progress)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeOverview() when $default != null:
return $default(_that.due,_that.recent,_that.progress);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Task> due,  List<Task> recent,  Map<int, ProjectProgress> progress)  $default,) {final _that = this;
switch (_that) {
case _HomeOverview():
return $default(_that.due,_that.recent,_that.progress);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Task> due,  List<Task> recent,  Map<int, ProjectProgress> progress)?  $default,) {final _that = this;
switch (_that) {
case _HomeOverview() when $default != null:
return $default(_that.due,_that.recent,_that.progress);case _:
  return null;

}
}

}

/// @nodoc


class _HomeOverview implements HomeOverview {
  const _HomeOverview({ List<Task> due = const <Task>[],  List<Task> recent = const <Task>[],  Map<int, ProjectProgress> progress = const <int, ProjectProgress>{}}): _due = due,_recent = recent,_progress = progress;
  

/// Open tasks that are overdue or due within a week, soonest first.
 final  List<Task> _due;
/// Open tasks that are overdue or due within a week, soonest first.
@override@JsonKey() List<Task> get due {
  if (_due is EqualUnmodifiableListView) return _due;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_due);
}

/// Open tasks changed last, newest first.
 final  List<Task> _recent;
/// Open tasks changed last, newest first.
@override@JsonKey() List<Task> get recent {
  if (_recent is EqualUnmodifiableListView) return _recent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recent);
}

/// Task counts by project id; projects without tasks are missing.
 final  Map<int, ProjectProgress> _progress;
/// Task counts by project id; projects without tasks are missing.
@override@JsonKey() Map<int, ProjectProgress> get progress {
  if (_progress is EqualUnmodifiableMapView) return _progress;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_progress);
}


/// Create a copy of HomeOverview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeOverviewCopyWith<_HomeOverview> get copyWith => __$HomeOverviewCopyWithImpl<_HomeOverview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeOverview&&const DeepCollectionEquality().equals(other.due, _due)&&const DeepCollectionEquality().equals(other.recent, _recent)&&const DeepCollectionEquality().equals(other.progress, _progress));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_due),const DeepCollectionEquality().hash(_recent),const DeepCollectionEquality().hash(_progress));
}

@override
String toString() {
    return 'HomeOverview(due: $due, recent: $recent, progress: $progress)';
}


}

/// @nodoc
abstract mixin class _$HomeOverviewCopyWith<$Res> implements $HomeOverviewCopyWith<$Res> {
  factory _$HomeOverviewCopyWith(_HomeOverview value, $Res Function(_HomeOverview) _then) = __$HomeOverviewCopyWithImpl;
@override @useResult
$Res call({
 List<Task> due, List<Task> recent, Map<int, ProjectProgress> progress
});




}
/// @nodoc
class __$HomeOverviewCopyWithImpl<$Res>
    implements _$HomeOverviewCopyWith<$Res> {
  __$HomeOverviewCopyWithImpl(this._self, this._then);

  final _HomeOverview _self;
  final $Res Function(_HomeOverview) _then;

/// Create a copy of HomeOverview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? due = null,Object? recent = null,Object? progress = null,}) {
  return _then(_HomeOverview(
due: null == due ? _self._due : due // ignore: cast_nullable_to_non_nullable
as List<Task>,recent: null == recent ? _self._recent : recent // ignore: cast_nullable_to_non_nullable
as List<Task>,progress: null == progress ? _self._progress : progress // ignore: cast_nullable_to_non_nullable
as Map<int, ProjectProgress>,
  ));
}


}

/// @nodoc
mixin _$ProjectProgress {

 int get total; int get done;/// When one of its tasks was changed last.
 DateTime? get lastChange;
/// Create a copy of ProjectProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectProgressCopyWith<ProjectProgress> get copyWith => _$ProjectProgressCopyWithImpl<ProjectProgress>(this as ProjectProgress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProjectProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectProgress&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.lastChange, _this.lastChange) || other.lastChange == _this.lastChange));
}


@override
int get hashCode {
  final _this = this as ProjectProgress;
  return Object.hash(runtimeType,_this.total,_this.done,_this.lastChange);
}

@override
String toString() {
  final _this = this as ProjectProgress;
  return 'ProjectProgress(total: ${_this.total}, done: ${_this.done}, lastChange: ${_this.lastChange})';
}


}

/// @nodoc
abstract mixin class $ProjectProgressCopyWith<$Res>  {
  factory $ProjectProgressCopyWith(ProjectProgress value, $Res Function(ProjectProgress) _then) = _$ProjectProgressCopyWithImpl;
@useResult
$Res call({
 int total, int done, DateTime? lastChange
});




}
/// @nodoc
class _$ProjectProgressCopyWithImpl<$Res>
    implements $ProjectProgressCopyWith<$Res> {
  _$ProjectProgressCopyWithImpl(this._self, this._then);

  final ProjectProgress _self;
  final $Res Function(ProjectProgress) _then;

/// Create a copy of ProjectProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? done = null,Object? lastChange = freezed,}) {
  return _then(ProjectProgress(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,lastChange: freezed == lastChange ? _self.lastChange : lastChange // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectProgress].
extension ProjectProgressPatterns on ProjectProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectProgress value)  $default,){
final _that = this;
switch (_that) {
case _ProjectProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectProgress value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  int done,  DateTime? lastChange)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectProgress() when $default != null:
return $default(_that.total,_that.done,_that.lastChange);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  int done,  DateTime? lastChange)  $default,) {final _that = this;
switch (_that) {
case _ProjectProgress():
return $default(_that.total,_that.done,_that.lastChange);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  int done,  DateTime? lastChange)?  $default,) {final _that = this;
switch (_that) {
case _ProjectProgress() when $default != null:
return $default(_that.total,_that.done,_that.lastChange);case _:
  return null;

}
}

}

/// @nodoc


class _ProjectProgress implements ProjectProgress {
  const _ProjectProgress({this.total = 0, this.done = 0, this.lastChange});
  

@override@JsonKey() final  int total;
@override@JsonKey() final  int done;
/// When one of its tasks was changed last.
@override final  DateTime? lastChange;

/// Create a copy of ProjectProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectProgressCopyWith<_ProjectProgress> get copyWith => __$ProjectProgressCopyWithImpl<_ProjectProgress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectProgress&&(identical(other.total, total) || other.total == total)&&(identical(other.done, done) || other.done == done)&&(identical(other.lastChange, lastChange) || other.lastChange == lastChange));
}


@override
int get hashCode {
    return Object.hash(runtimeType,total,done,lastChange);
}

@override
String toString() {
    return 'ProjectProgress(total: $total, done: $done, lastChange: $lastChange)';
}


}

/// @nodoc
abstract mixin class _$ProjectProgressCopyWith<$Res> implements $ProjectProgressCopyWith<$Res> {
  factory _$ProjectProgressCopyWith(_ProjectProgress value, $Res Function(_ProjectProgress) _then) = __$ProjectProgressCopyWithImpl;
@override @useResult
$Res call({
 int total, int done, DateTime? lastChange
});




}
/// @nodoc
class __$ProjectProgressCopyWithImpl<$Res>
    implements _$ProjectProgressCopyWith<$Res> {
  __$ProjectProgressCopyWithImpl(this._self, this._then);

  final _ProjectProgress _self;
  final $Res Function(_ProjectProgress) _then;

/// Create a copy of ProjectProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? done = null,Object? lastChange = freezed,}) {
  return _then(_ProjectProgress(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,lastChange: freezed == lastChange ? _self.lastChange : lastChange // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
