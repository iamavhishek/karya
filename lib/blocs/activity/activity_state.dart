part of 'activity_bloc.dart';

final class ActivityState extends Equatable {
  const ActivityState({this.entries = const []});

  /// Newest first, with the task's id, key and title.
  final List<(ActivityEntry, int, String, String)> entries;

  @override
  List<Object?> get props => [entries];
}
