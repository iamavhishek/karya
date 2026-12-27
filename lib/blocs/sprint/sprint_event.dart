part of 'sprint_bloc.dart';

sealed class SprintEvent extends Equatable {
  const SprintEvent([this.requestId = 0]);
  final int requestId;

  @override
  List<Object?> get props => [requestId];
}

final class SprintProjectOpened extends SprintEvent {
  const SprintProjectOpened(this.projectId);
  final int projectId;

  @override
  List<Object?> get props => [projectId];
}

/// Loads the open project's sprints again after a change made elsewhere.
final class SprintRefreshed extends SprintEvent {
  const SprintRefreshed();
}

/// Adds a sprint to the open project, or edits [id] when given.
final class SprintSaved extends SprintEvent {
  const SprintSaved(super.requestId, {this.id, this.name = '', this.goal = ''});
  final int? id;
  final String name;
  final String goal;

  @override
  List<Object?> get props => [requestId, id, name, goal];
}

final class SprintBegun extends SprintEvent {
  const SprintBegun(super.requestId, this.id, this.start, this.end);
  final int id;
  final DateTime start;
  final DateTime end;

  @override
  List<Object?> get props => [requestId, id, start, end];
}

/// Open tasks go to [moveOpenTasksTo], or the backlog when null.
final class SprintFinished extends SprintEvent {
  const SprintFinished(super.requestId, this.id, {this.moveOpenTasksTo});
  final int id;
  final int? moveOpenTasksTo;

  @override
  List<Object?> get props => [requestId, id, moveOpenTasksTo];
}

final class SprintDeleted extends SprintEvent {
  const SprintDeleted(super.requestId, this.id);
  final int id;

  @override
  List<Object?> get props => [requestId, id];
}
