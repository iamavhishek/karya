part of 'activity_bloc.dart';

sealed class ActivityEvent extends Equatable {
  const ActivityEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the changes, at the start and after a change made elsewhere.
final class ActivityRefreshed extends ActivityEvent {
  const ActivityRefreshed();
}
